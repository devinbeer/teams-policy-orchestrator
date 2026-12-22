import os
from pathlib import Path
import subprocess

directory = Path(__file__).resolve().parent

scripts = [
    directory / "Connect-TeamsAdmin.ps1",
    directory / "Set-TeamsE911Assignments.ps1",
    directory / "Set-TeamsAppPolicy.ps1"
]

def run_scripts():
    ps_commands = "; ".join([f"& '{s}'" for s in scripts])

    try:
        with subprocess.Popen(
            ["pwsh-preview", "-Command", ps_commands],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            bufsize=1,
        ) as proc:
            for line in proc.stdout:
                print(line, end="", flush=True)
    except FileNotFoundError:
        print("'pwsh-preview' was not found on PATH.")
        return

    if proc.returncode != 0:
        print(f"PowerShell exited with code {proc.returncode}")

run_scripts()
