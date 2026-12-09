"""Select changed daily examples; shared CI changes trigger all examples."""
import json
import os
from pathlib import Path
import re
import subprocess

days = sorted(
    p.parent.name for p in Path(".").glob("day*/pubspec.yaml")
    if re.fullmatch(r"day\d{3}_[a-z0-9_]+", p.parent.name)
)
requested = os.getenv("REQUESTED", "").strip()
event = os.getenv("EVENT", "")
before = os.getenv("BEFORE", "")
if event == "workflow_dispatch":
    if requested and requested not in days:
        raise SystemExit(f"Unknown example: {requested}")
    selected = [requested] if requested else days
elif not before or set(before) == {"0"}:
    selected = days
else:
    diff = subprocess.run(
        ["git", "diff", "--name-only", before, "HEAD"],
        capture_output=True, text=True,
    )
    paths = diff.stdout.splitlines()
    if diff.returncode or any(
        p.startswith(("ci/", ".github/workflows/")) for p in paths
    ):
        selected = days
    else:
        touched = {p.split("/", 1)[0] for p in paths}
        selected = [day for day in days if day in touched]

with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
    print(f"matrix={json.dumps(selected)}", file=output)
    print(f"count={len(selected)}", file=output)
print("Selected:", selected)
