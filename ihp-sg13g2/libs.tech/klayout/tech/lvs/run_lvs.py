#!/usr/bin/env python3

# ==========================================================================
# Copyright 2024 IHP PDK Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# SPDX-License-Identifier: Apache-2.0
# ==========================================================================

"""Run IHP 130nm BiCMOS Open Source PDK - SG13G2 LVS."""

import argparse
import os
from pathlib import Path
import logging
import klayout
import klayout.db
from datetime import datetime, timezone
from subprocess import Popen, PIPE, STDOUT
import re
import time
import sys


class ConsoleColorFormatter(logging.Formatter):
    """Color formatter for console logs (file logs remain plain)."""

    RESET = "\033[0m"
    COLORS = {
        logging.DEBUG: "\033[36m",     # cyan
        logging.INFO: "\033[32m",      # green
        logging.WARNING: "\033[33m",   # yellow
        logging.ERROR: "\033[31m",     # red
        logging.CRITICAL: "\033[41m",  # red background
    }

    def __init__(self, fmt, datefmt=None, use_color=False):
        super().__init__(fmt=fmt, datefmt=datefmt)
        self.use_color = use_color

    def format(self, record):
        original_levelname = record.levelname
        if self.use_color:
            color = self.COLORS.get(record.levelno, "")
            if color:
                record.levelname = f"{color}{record.levelname}{self.RESET}"
        output = super().format(record)
        record.levelname = original_levelname
        return output


class ImportantEventCollector(logging.Handler):
    """Collect warning/error messages for end-of-run summary."""

    def __init__(self):
        super().__init__(level=logging.WARNING)
        self.warnings = []
        self.errors = []

    def emit(self, record):
        message = record.getMessage()
        if record.levelno >= logging.ERROR:
            self.errors.append(message)
        elif record.levelno >= logging.WARNING:
            self.warnings.append(message)


class KLayoutRunError(RuntimeError):
    """Raised when KLayout LVS execution fails."""

    def __init__(self, message, artifacts, returncode, stdout_text="", stderr_text=""):
        super().__init__(message)
        self.artifacts = artifacts
        self.returncode = returncode
        self.stdout_text = stdout_text or ""
        self.stderr_text = stderr_text or ""


def setup_logging(lvs_run_dir, run_name):
    """Configure console/file logging and return collector + main log path."""
    log_format = "%(asctime)s | %(levelname)-7s | %(message)s"
    log_datefmt = "%d-%b-%Y %H:%M:%S"
    main_log_path = os.path.join(lvs_run_dir, f"{run_name}.log")

    root = logging.getLogger()
    root.setLevel(logging.DEBUG)
    root.handlers.clear()

    file_handler = logging.FileHandler(main_log_path)
    file_handler.setFormatter(logging.Formatter(fmt=log_format, datefmt=log_datefmt))

    use_color = sys.stderr.isatty() and os.environ.get("NO_COLOR") is None and os.environ.get("TERM") != "dumb"
    console_handler = logging.StreamHandler()
    console_handler.setFormatter(
        ConsoleColorFormatter(fmt=log_format, datefmt=log_datefmt, use_color=use_color)
    )

    collector = ImportantEventCollector()

    root.addHandler(file_handler)
    root.addHandler(console_handler)
    root.addHandler(collector)

    return collector, main_log_path


def evaluate_run_outcome(
    exit_code, klayout_output, layout_netlist_path=None
):
    """
    Extract final run outcome message from the exit code and the status line of the rule deck.

    Files in the run directory are not read, they can be left from an earlier run.
    """
    if exit_code != 0:
        return f"FAIL (the run stopped with exit code {exit_code})."

    status = re.findall(r" : LVS_STATUS: (\w+)$", klayout_output, re.MULTILINE)
    if status == ["NET_ONLY"]:
        if layout_netlist_path:
            return "NET_ONLY mode: output netlist generated from --layout_netlist input."
        return "NET_ONLY mode: extracted netlist generated from layout only."
    if status == ["MATCH"]:
        return "Comparison mode: PASS (netlists match)."
    if status == ["MISMATCH"]:
        return "Comparison mode: FAIL (netlists do not match)."
    return "FAIL (the run ended without a result)."


def collect_layout_log_signals(klayout_output, limit=5):
    """Collect warning/error messages from the KLayout output of this run."""
    warning_lines = []
    error_lines = []

    for raw_line in klayout_output.splitlines():
        line = raw_line.strip()
        if "WARNING :" in line or line.startswith("WARNING:"):
            warning_lines.append(line)
        elif "ERROR :" in line or line.startswith("ERROR:"):
            error_lines.append(line)

    warning_lines = list(dict.fromkeys(warning_lines))[:limit]
    error_lines = list(dict.fromkeys(error_lines))[:limit]
    return warning_lines, error_lines


def _summary_status_from_outcome(outcome_text):
    """Map free-form outcome text to a compact status label."""
    outcome = (outcome_text or "").upper()
    if "PASS" in outcome:
        return "PASS"
    if "FAIL" in outcome:
        return "FAIL"
    if "NET_ONLY" in outcome:
        return "NET_ONLY"
    return "FAIL"


def _truncate_text(value, max_len):
    """Truncate long summary values so the table stays readable."""
    text = str(value) if value is not None else "n/a"
    if len(text) <= max_len:
        return text
    return text[: max_len - 3] + "..."


def _emit_summary_table(rows, key_width=16, value_width=None):
    """Emit an ASCII summary table."""
    if value_width is None:
        max_value_len = max(len(str(value)) for _, value in rows) if rows else 0
        value_width = max(60, max_value_len)

    border = f"+-{'-' * key_width}-+-{'-' * value_width}-+"
    logging.info(border)
    for key, value in rows:
        logging.info(
            "| %s | %s |",
            _truncate_text(key, key_width).ljust(key_width),
            _truncate_text(value, value_width).ljust(value_width),
        )
    logging.info(border)


def emit_important_summary(run_dir, run_meta, collector, total_time):
    """Print a compact recap of the most important run information."""
    logging.info("==============================================================================")
    logging.info("Important Summary")

    layout_path = run_meta.get("layout_path") if run_meta else None
    topcell = run_meta.get("topcell") if run_meta else None
    effective_net_only = run_meta.get("effective_net_only") if run_meta else False
    run_mode = "NET_ONLY" if effective_net_only else "COMPARE"
    outcome = run_meta.get("outcome", "n/a") if run_meta else "n/a"
    status = _summary_status_from_outcome(outcome)

    klayout_warns, klayout_errs = collect_layout_log_signals(
        run_meta.get("klayout_output", "") if run_meta else ""
    )
    script_warns = list(dict.fromkeys(collector.warnings))
    script_errs = list(dict.fromkeys(collector.errors))

    all_warns = list(dict.fromkeys(script_warns + klayout_warns))
    all_errs = list(dict.fromkeys(script_errs + klayout_errs))

    rows = [
        ("Status", status),
        ("Mode", run_mode),
        ("Outcome", outcome),
        ("Layout", os.path.basename(layout_path) if layout_path else "n/a"),
        ("Top Cell", topcell or "n/a"),
        ("Results Dir", run_dir),
        ("Warnings", str(len(all_warns))),
        ("Errors", str(len(all_errs))),
        ("Run Time (s)", str(total_time)),
    ]
    _emit_summary_table(rows)

    if all_errs:
        logging.error("Key errors:")
        for msg in all_errs[:5]:
            logging.error("  - %s", msg)
    if all_warns:
        logging.warning("Key warnings:")
        for msg in all_warns[:5]:
            logging.warning("  - %s", msg)

    logging.info("==============================================================================")


def _get_required_klayout_version():
    """
    Read the required KLayout version from the repo-level versions.txt
    (single source of truth). Returns ((major, minor, patch), raw_string).
    """
    versions_txt = Path(__file__).resolve().parents[5] / "versions.txt"
    try:
        with open(versions_txt, "r") as f:
            for line in f:
                parts = line.strip().split()
                if len(parts) == 2 and parts[0] == "klayout":
                    return tuple(int(x) for x in parts[1].split(".")), parts[1]
    except (OSError, ValueError) as e:
        logging.error(f"Could not read klayout version from {versions_txt}: {e}")
        exit(1)
    logging.error(f"klayout entry not found in {versions_txt}")
    exit(1)


def check_klayout_version():
    """
    Check klayout version and makes sure it meets the required version
    specified in the repo-level versions.txt.
    """
    required_tuple, required_str = _get_required_klayout_version()

    klayout_v_ = os.popen("klayout -b -v").read()
    klayout_v_ = klayout_v_.split("\n")[0]

    if klayout_v_ == "":
        logging.error("Klayout is not found. Please make sure klayout is installed.")
        exit(1)

    try:
        klayout_v_list = tuple(int(v) for v in klayout_v_.split(" ")[-1].split("."))
    except ValueError:
        logging.error(f"Was not able to parse klayout version from: '{klayout_v_}'")
        exit(1)

    if not 1 <= len(klayout_v_list) <= 3:
        logging.error("Was not able to get klayout version properly.")
        exit(1)

    # Pad to 3 components for comparison
    padded = klayout_v_list + (0,) * (3 - len(klayout_v_list))

    if padded < required_tuple:
        logging.error(f"Prerequisites at a minimum: KLayout {required_str} (from versions.txt)")
        logging.error(
            "Using this klayout version has not been assessed. Limits are unknown"
        )
        exit(1)

    logging.info(f"Your Klayout version is: {klayout_v_} (required >= {required_str})")

    # Warn if the imported klayout Python package version drifts from the binary.
    binary_version_str = klayout_v_.split(" ")[-1]
    pip_version = getattr(klayout, "__version__", None)
    if pip_version and pip_version != binary_version_str:
        logging.warning(
            f"KLayout binary version ({binary_version_str}) differs from the imported "
            f"klayout Python package version ({pip_version}). "
            f"Re-align with: pip install klayout=={binary_version_str}"
        )


def check_layout_type(layout_path):
    """
    Checks if the layout provided is GDS2 or OASIS. Otherwise, kill the process.

    Parameters
    ----------
    layout_path : string
        string that represent the path of the layout.

    Returns
    -------
    string
        string that represent full absolute layout path.
    """

    if not os.path.isfile(layout_path):
        logging.error(
            f"GDS file path {layout_path} provided doesn't exist or not a file."
        )
        exit(1)

    if ".gds" not in layout_path and ".oas" not in layout_path:
        logging.error(
            f"Layout {layout_path} is not in GDS2 or OASIS format, please recheck."
        )
        exit(1)

    return layout_path


def get_top_cell_names(gds_path):
    """
    Get the top cell names from the GDS file.

    Parameters
    ----------
    gds_path : string
        Path to the target GDS file.

    Returns
    -------
    List of string
        Names of the top cell in the layout.
    """
    layout = klayout.db.Layout()
    layout.read(gds_path)
    top_cells = [t.name for t in layout.top_cells()]

    return top_cells


def get_run_top_cell_name(args, layout_path):
    """
    Get the top cell name to use for running. If it's provided by the user, we use the user input.
    If not, we get it from the GDS file.

    Parameters
    ----------
    args : argparse.Namespace
        Parsed command-line arguments.
    layout_path : string
        Path to the target layout.

    Returns
    -------
    string
        Name of the topcell to use in run.

    """

    if args.topcell:
        topcell = args.topcell
    else:
        layout_topcells = get_top_cell_names(layout_path)
        if len(layout_topcells) > 1:
            logging.error(
                "Layout has multiple topcells. Use --topcell to determine which topcell you want."
            )
            exit(1)
        else:
            topcell = layout_topcells[0]

    return topcell


def normalize_optional_path(path_value):
    """
    Normalize optional file path arguments.

    Parameters
    ----------
    path_value : str or None
        Path value to normalize.

    Returns
    -------
    str or None
        Absolute normalized path, or None when empty/missing.
    """
    if path_value is None:
        return None

    path_value = path_value.strip()
    if path_value == "":
        return None

    return os.path.abspath(os.path.expanduser(path_value))


def safe_abs_path(path_value):
    """
    Safely normalize an optional path for reporting.

    Parameters
    ----------
    path_value : str or None
        Path value to normalize.

    Returns
    -------
    str or None
        Absolute normalized path, or None when empty/missing.
    """
    normalized = normalize_optional_path(path_value)
    return normalized if normalized else None


def create_dummy_layout(layout_path, topcell_name):
    """
    Create a temporary empty layout with one top cell.

    Parameters
    ----------
    layout_path : str
        Output path for the temporary layout.
    topcell_name : str
        Top cell name for the temporary layout.
    """
    layout = klayout.db.Layout()
    layout.dbu = 0.001
    layout.create_cell(topcell_name)
    layout.write(layout_path)


def generate_klayout_switches(
    args, layout_path, netlist_path, layout_netlist_path, effective_net_only
):
    """
    Parse all the args from input to prepare switches for LVS run.

    Parameters
    ----------
    args : argparse.Namespace
        Parsed command-line arguments.
    layout_path : string
        Path to the layout file that we will run LVS on.
    netlist_path : string or None
        Path to the netlist file that we will run LVS on.
        If None, schematic loading is delegated to the runset fallback logic.
    layout_netlist_path : string or None
        Optional path to a pre-extracted layout-side netlist. When provided,
        the runset uses this netlist for the layout side and skips extraction.
    effective_net_only : bool
        Effective net-only mode for this run.

    Returns
    -------
    dict
        Dictionary that represent all run switches passed to klayout.
    """
    switches = dict()

    if args.run_mode in ["flat", "deep"]:
        run_mode = args.run_mode
    else:
        logging.error("Allowed klayout modes are (flat , deep) only")
        exit(1)

    switches = {
        "run_mode": run_mode,
        "no_net_names": "true" if args.no_net_names else "false",
        "spice_comments": "true" if args.spice_comments else "false",
        "net_only": "true" if effective_net_only else "false",
        "top_lvl_pins": "true" if args.top_lvl_pins else "false",
        "no_simplify": "true" if args.no_simplify else "false",
        "no_series_res": "true" if args.no_series_res else "false",
        "no_parallel_res": "true" if args.no_parallel_res else "false",
        "combine_devices": "true" if args.combine_devices else "false",
        "disable_tap_extraction": "true" if args.disable_tap_extraction else "false",
        "purge": "true" if args.purge else "false",
        "purge_nets": "true" if args.purge_nets else "false",
        "purge_devices": "true" if args.purge_devices else "false",
        "topcell": get_run_top_cell_name(args, layout_path),
        "input": os.path.abspath(layout_path),
        "schematic": os.path.abspath(netlist_path) if netlist_path else None,
        "layout_netlist": os.path.abspath(layout_netlist_path) if layout_netlist_path else None,
        "ignore_top_ports_mismatch": "true" if args.ignore_top_ports_mismatch else "false",
        "implicit_nets": f'"{args.implicit_nets}"' if args.implicit_nets else '""',
    }

    return switches


def build_switches_string(sws: dict):
    """
    Build switches string from dictionary.

    Parameters
    ----------
    sws : dict
        Dictionary that holds the Antenna switches.
    """
    return " ".join(f"-rd {k}={v}" for k, v in sws.items() if v is not None)


def last_change(path):
    """Return the time of the last change of a regular file, otherwise None."""
    return os.stat(path).st_mtime_ns if os.path.isfile(path) else None


def is_complete_netlist(path, circuits):
    """Check that a SPICE netlist has this number of circuits, each with its end."""
    starts = ends = 0
    line = b""
    with open(path, "rb") as netlist:
        for line in netlist:
            starts += line.startswith(b".SUBCKT ")
            ends += line.startswith(b".ENDS")
    return line.endswith(b"\n") and starts == ends == circuits


def is_complete_database(path):
    """Check that all brackets of an .lvsdb file are closed and that the comparison is its last section."""
    depth = 0
    section = line = b""
    with open(path, "rb") as database:
        for line in database:
            if depth == 0 and not line.startswith(b"#"):
                section = line
            if b"'" in line:
                line = re.sub(rb"'(?:\\.|[^'\\])*'", b"", line)
            depth += line.count(b"(") - line.count(b")")
    return line.endswith(b"\n") and depth == 0 and section.startswith(b"Z(")


def check_lvs_results(results_db_files: list):
    """
    Checks the results db generated from run and report at the end if the LVS run failed or passed.

    Parameters
    ----------
    results_db_files : list
        A list of strings that represent paths to results databases of all the LVS runs.
    """

    if isinstance(results_db_files, str):
        results_db_files = [results_db_files]

    if len(results_db_files) < 1:
        logging.error("Klayout did not generate any db results. Please check run logs")
        exit(1)


def run_check(lvs_file: str, path: str, run_dir: str, sws: dict):
    """
    Run LVS check.

    Parameters
    ----------
    lvs_file : str
        String that has the file full path to run.
    path : str
        String that holds the full path of the layout.
    run_dir : str
        String that holds the full path of the run location.
    sws : dict
        Dictionary that holds all switches that needs to be passed to the antenna checks.

    Returns
    -------
    dict
        Output artifact paths generated for this run.

    """

    logging.info(
        f'Running SG13G2 LVS checks on design {path} on cell {sws["topcell"]}'
    )

    layout_base_name = os.path.basename(path).split(".")[0]
    new_sws = sws.copy()
    report_path = os.path.join(run_dir, f"{layout_base_name}.lvsdb")
    log_path = os.path.join(run_dir, f"{layout_base_name}.log")
    ext_net_path = os.path.join(run_dir, f"{layout_base_name}_extracted.cir")
    new_sws["report"] = report_path
    new_sws["log"] = log_path
    new_sws["target_netlist"] = ext_net_path

    sws_str = build_switches_string(new_sws)

    outputs = [ext_net_path] if sws["net_only"] == "true" else [ext_net_path, report_path]
    earlier = {path: last_change(path) for path in outputs}

    run_str = f"klayout -b -r {lvs_file} {sws_str}"
    proc = Popen(
        run_str,
        shell=True,
        text=True,
        stdout=PIPE,
        stderr=STDOUT,
        bufsize=1,
    )

    output_lines = []
    if proc.stdout:
        for line in proc.stdout:
            output_lines.append(line)
            sys.stdout.write(line)
            sys.stdout.flush()
    proc.wait()
    combined_output = "".join(output_lines)

    returncode = proc.returncode
    if returncode == 0:
        # KLayout writes the files after the last line of the rule deck, and its exit
        # status is 0 even if that fails or only a part of a file is written.
        circuits = re.findall(r" : LVS_CIRCUITS: (\d+)$", combined_output, re.MULTILINE)
        for path in outputs:
            if last_change(path) in (None, earlier[path]):
                complete = False
            elif path == ext_net_path:
                complete = len(circuits) == 1 and is_complete_netlist(path, int(circuits[0]))
            else:
                complete = is_complete_database(path)
            if not complete:
                logging.error("KLayout did not write the result file %s completely.", path)
                returncode = 1

    if returncode != 0:
        raise KLayoutRunError(
            "KLayout LVS execution failed.",
            artifacts={
                "report_path": report_path,
                "layout_log_path": log_path,
                "extracted_netlist_path": ext_net_path,
            },
            returncode=returncode,
            stdout_text=combined_output,
            stderr_text=combined_output,
        )

    return {
        "report_path": report_path,
        "layout_log_path": log_path,
        "extracted_netlist_path": ext_net_path,
        "klayout_output": combined_output,
    }


def main(lvs_run_dir: str, args: argparse.Namespace):
    """
    Main function to run the LVS.

    Parameters
    ----------
    lvs_run_dir : str
        String with absolute path of the full run dir.
    args : argparse.Namespace
        Parsed command-line arguments.
    """

    # Check Klayout version
    check_klayout_version()

    # Resolve optional input paths.
    layout_path = normalize_optional_path(args.layout)
    netlist_path = normalize_optional_path(args.netlist)
    layout_netlist_path = normalize_optional_path(args.layout_netlist)

    # Resolve run mode behavior.
    effective_net_only = args.net_only

    # Layout is required for extraction flow. For layout-netlist flow, create a dummy layout automatically.
    if layout_path is None:
        if layout_netlist_path is None:
            logging.error(
                "Missing required input: provide --layout for extraction flow, "
                "or provide --layout_netlist for netlist-vs-netlist flow."
            )
            exit(1)

        dummy_topcell = args.topcell if args.topcell else "TOP"
        if not args.topcell:
            logging.warning(
                "No --topcell was provided with --layout_netlist and no --layout. "
                "Using autogenerated top cell name: TOP"
            )

        layout_path = os.path.join(lvs_run_dir, "__layout_netlist_dummy__.gds")
        create_dummy_layout(layout_path, dummy_topcell)
        logging.info(
            "No layout was provided. Generated temporary empty layout for netlist flow at: %s",
            layout_path,
        )
    else:
        if not os.path.exists(layout_path):
            logging.error(
                f"The input GDS file path {layout_path} doesn't exist, please recheck."
            )
            exit(1)
        layout_path = check_layout_type(layout_path)

    if netlist_path is None and not args.net_only:
        logging.warning(
            "No netlist was provided and --net_only was not set. "
            "LVS comparison is disabled for this run; forcing --net_only behavior."
        )
        effective_net_only = True
    elif netlist_path is not None and args.net_only:
        logging.warning(
            "Both --netlist and --net_only were provided. "
            "The netlist input is ignored because net-only extraction was requested."
        )
        netlist_path = None

    # Check netlist file existence (only when it is used for comparison).
    if not effective_net_only and netlist_path:
        if not os.path.exists(netlist_path):
            logging.error(
                f"The input netlist file path {netlist_path} doesn't exist, please recheck."
            )
            exit(1)
        if not os.path.isfile(netlist_path):
            logging.error(
                f"The input netlist path {netlist_path} is not a file, please recheck."
            )
            exit(1)
    if layout_netlist_path:
        if not os.path.exists(layout_netlist_path):
            logging.error(
                f"The input layout netlist file path {layout_netlist_path} doesn't exist, please recheck."
            )
            exit(1)
        if not os.path.isfile(layout_netlist_path):
            logging.error(
                f"The input layout netlist path {layout_netlist_path} is not a file, please recheck."
            )
            exit(1)

    lvs_rule_deck = os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "sg13g2.lvs"
    )

    # Get run switches
    switches = generate_klayout_switches(
        args, layout_path, netlist_path, layout_netlist_path, effective_net_only
    )

    # Run LVS check
    run_artifacts = run_check(lvs_rule_deck, layout_path, lvs_run_dir, switches)

    # Check run
    check_lvs_results(run_artifacts["report_path"])

    return {
        "layout_path": layout_path,
        "topcell": switches["topcell"],
        "netlist_path_used": netlist_path,
        "layout_netlist_path_used": layout_netlist_path,
        "effective_net_only": effective_net_only,
        "report_path": run_artifacts["report_path"],
        "layout_log_path": run_artifacts["layout_log_path"],
        "extracted_netlist_path": run_artifacts["extracted_netlist_path"],
        "klayout_output": run_artifacts["klayout_output"],
    }


# ================================================================
# -------------------------- MAIN --------------------------------
# ================================================================


if __name__ == "__main__":
    USAGE = """
    run_lvs.py (--help | -h)
    run_lvs.py [--layout=<layout_path>]
               [--netlist=<netlist_path>] [--layout_netlist=<layout_netlist_path>] [--run_dir=<run_dir_path>]
               [--topcell=<topcell_name>] [--run_mode=<run_mode>]
               [--no_net_names] [--spice_comments] [--net_only] [--no_simplify]
               [--no_series_res] [--no_parallel_res] [--combine_devices] [--top_lvl_pins]
               [--disable_tap_extraction]
               [--purge] [--purge_nets] [--purge_devices] [--ignore_top_ports_mismatch]
               [--implicit_nets=<nets>] [--fail_on_mismatch]
    """

    parser = argparse.ArgumentParser(
        description="Run IHP SG13G2 LVS checks.",
        usage=USAGE,
    )
    parser.add_argument(
        "--layout",
        type=str,
        default=None,
        help="Optional path to input GDS/OAS layout. Required unless --layout_netlist is provided.",
    )
    parser.add_argument(
        "--netlist",
        type=str,
        default=None,
        help="Optional path to schematic netlist (.cdl/.spice/.cir).",
    )
    parser.add_argument(
        "--layout_netlist",
        type=str,
        default=None,
        help=(
            "Optional path to layout-side netlist (.cdl/.spice/.cir). "
            "When provided, layout extraction is skipped and this netlist is used instead."
        ),
    )
    parser.add_argument(
        "--run_dir",
        type=str,
        default=None,
        help="Run directory for outputs. Default creates timestamped dir in cwd.",
    )
    parser.add_argument("--topcell", type=str, help="Top cell name to run.")
    parser.add_argument(
        "--run_mode",
        type=str,
        choices=["flat", "deep"],
        default="flat",
        help="KLayout run mode. [default: flat]",
    )
    parser.add_argument("--no_net_names", action="store_true", help="Omit net names in extracted netlist.")
    parser.add_argument("--spice_comments", action="store_true", help="Include comments in extracted netlist.")
    parser.add_argument("--net_only", action="store_true", help="Generate extracted netlist only (skip comparison).")
    parser.add_argument("--no_simplify", action="store_true", help="Disable simplify on layout/schematic netlists.")
    parser.add_argument("--no_series_res", action="store_true", help="Disable resistor series simplification.")
    parser.add_argument("--no_parallel_res", action="store_true", help="Disable resistor parallel simplification.")
    parser.add_argument("--combine_devices", action="store_true", help="Enable generic device combination.")
    parser.add_argument(
        "--disable_tap_extraction",
        action="store_true",
        help="Skip ntap1/ptap1 device extraction so taps are not required in the schematic "
             "(aligns with Magic+Netgen LVS). Extraction is enabled by default.",
    )
    parser.add_argument("--top_lvl_pins", action="store_true", help="Create top-level pins in netlists.")
    parser.add_argument("--purge", action="store_true", help="Purge unused nets/devices.")
    parser.add_argument("--purge_nets", action="store_true", help="Purge floating nets.")
    parser.add_argument("--purge_devices", action="store_true", help="Purge unused devices.")

    parser.add_argument(
        "--implicit_nets",
        type=str,
        default=None,
        help=(
            "Comma-separated net names/patterns for implicit connections "
            '(case-sensitive), e.g. "VDD,VSS" or "*".'
        ),
    )
    parser.add_argument(
        "--ignore_top_ports_mismatch",
        action="store_true",
        help="Ignore top-level port mismatches during comparison.",
    )
    parser.add_argument(
        "--fail_on_mismatch",
        action="store_true",
        help="Exit with status 1 if the netlists do not match. By default only a run that "
             "stops with an error does.",
    )
    args = parser.parse_args()

    # Generate a timestamped run directory name
    now_str = datetime.now(timezone.utc).strftime("lvs_run_%Y_%m_%d_%H_%M_%S")

    if args.run_dir in ["pwd", "", None]:
        lvs_run_dir = os.path.join(os.path.abspath(os.getcwd()), now_str)
    else:
        lvs_run_dir = os.path.abspath(args.run_dir)

    os.makedirs(lvs_run_dir, exist_ok=True)

    # Setup logging
    collector, _ = setup_logging(lvs_run_dir, now_str)

    # Start of execution time
    t0 = time.time()
    run_meta = None
    exit_code = 0

    try:
        # Calling main function
        run_meta = main(lvs_run_dir, args)
    except SystemExit as e:
        exit_code = e.code if isinstance(e.code, int) else 1
    except KLayoutRunError as e:
        logging.error("KLayout run failed with exit code %s.", e.returncode)
        for line in e.stderr_text.splitlines():
            stripped = line.strip()
            if not stripped:
                continue
            if stripped.startswith("WARNING:") or "WARNING :" in stripped:
                logging.warning("KLayout stderr: %s", stripped)
            elif stripped.startswith("ERROR:") or "ERROR :" in stripped:
                logging.error("KLayout stderr: %s", stripped)

        run_meta = {
            "layout_path": safe_abs_path(args.layout),
            "topcell": args.topcell,
            "netlist_path_used": normalize_optional_path(args.netlist),
            "layout_netlist_path_used": normalize_optional_path(args.layout_netlist),
            "effective_net_only": args.net_only,
            "report_path": e.artifacts.get("report_path"),
            "layout_log_path": e.artifacts.get("layout_log_path"),
            "extracted_netlist_path": e.artifacts.get("extracted_netlist_path"),
            "klayout_output": e.stdout_text,
        }
        exit_code = e.returncode
    except Exception:
        logging.exception("Unhandled exception during LVS run.")
        exit_code = 1
    finally:
        if run_meta is None:
            run_meta = {
                "layout_path": safe_abs_path(args.layout),
                "topcell": args.topcell,
                "netlist_path_used": normalize_optional_path(args.netlist),
                "layout_netlist_path_used": normalize_optional_path(args.layout_netlist),
                "effective_net_only": args.net_only,
            }
        if run_meta:
            run_meta["outcome"] = evaluate_run_outcome(
                exit_code,
                run_meta.get("klayout_output", ""),
                run_meta.get("layout_netlist_path_used"),
            )
        logging.getLogger().removeHandler(collector)
        emit_important_summary(
            lvs_run_dir,
            run_meta,
            collector,
            round(time.time() - t0, 3),
        )

        # Without --fail_on_mismatch a mismatch is the only FAIL with exit status 0
        if exit_code == 0 and _summary_status_from_outcome(run_meta["outcome"]) == "FAIL":
            exit_code = int(args.fail_on_mismatch or "do not match" not in run_meta["outcome"])

    if exit_code != 0:
        raise SystemExit(exit_code)
