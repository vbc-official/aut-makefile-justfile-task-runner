#!/usr/bin/env python3
"""Python runner and input validator for aut-makefile-justfile-task-runner."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "249",
  "slug": "aut-makefile-justfile-task-runner",
  "title": "Standardizing Project Commands with Justfile and Makefile Targets",
  "description": "Creates cross-platform, self-documenting Justfile and Makefile task runners with `.PHONY` guards, strict shell settings, parameter support, and consistent `dev`, `test`, `lint`, and `build` targets.",
  "category": "Workflow Automation & Scripting",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Runner Choice",
      "detail": "`justfile` (`just`), GNU `Makefile`, or both (a `Makefile` shim or primary `justfile`)."
    },
    {
      "field": "Target Operating Systems",
      "detail": "Linux/macOS only, or Windows PowerShell + Linux/macOS cross-platform support."
    },
    {
      "field": "Standard Project Verbs",
      "detail": "Required commands (`setup`, `dev`, `lint`, `fmt`, `test`, `build`, `clean`, `deploy`)."
    },
    {
      "field": "Environment Loading",
      "detail": "Whether `.env` should be loaded automatically (`set dotenv-load` in justfile) and required tool checks."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Define Standard Target Vocabulary",
      "actions": [
        "Standardize top-level targets: `help` (default), `setup`/`install`, `dev`, `lint`, `fmt`, `test`, `build`, and `clean`.",
        "Add brief `##` (Makefile) or `#` (justfile) doc comments above each target so `make help` / `just --list` renders cleanly."
      ]
    },
    {
      "stepTitle": "Configure Strict Execution and Cross-Platform Shell",
      "actions": [
        "In `justfile`, enable `set dotenv-load := true` and `set windows-shell := [\"powershell.exe\", \"-NoLogo\", \"-Command\"]` if Windows is supported.",
        "In `Makefile`, set `SHELL := /usr/bin/env bash`, `.SHELLFLAGS := -eu -o pipefail -c`, and `.DELETE_ON_ERROR:`."
      ]
    },
    {
      "stepTitle": "Add Phony Declarations and Parameter Guards",
      "actions": [
        "In `Makefile`, add `.PHONY:` for all task targets so a file named `test` or `build` never shadows the command.",
        "In `justfile`, use typed/defaulted recipe parameters (e.g. `test filter=\"\":`) instead of awkward `ARGS=` env workarounds."
      ]
    },
    {
      "stepTitle": "Delegate Complex Logic to Scripts",
      "actions": [
        "Keep recipes to 1-5 clear lines; call `./scripts/...` for anything needing loops, traps, or conditionals.",
        "Use `@` prefix (or `just` `@recipe`) only for echo/banner lines so failing commands remain visible."
      ]
    },
    {
      "stepTitle": "Test All Targets on Clean Environment",
      "actions": [
        "Run `make help` / `just --list` and verify every documented target executes cleanly.",
        "Verify `clean` removes only build/cache artifacts and never deletes `.env` or source files."
      ]
    }
  ],
  "rules": [
    "Makefile `.PHONY` rule: if a directory `docs/` or `build/` exists, `make build` will print `'build' is up to date` unless `.PHONY: build` is declared.",
    "Makefile variable escaping: literal shell `$` inside a Makefile recipe MUST be doubled (`$$VAR`).",
    "Justfile recipe guard: use `set fallback := true` in nested directories if subprojects should inherit root recipes.",
    "Safe default target: running bare `make` or `just` with no arguments should print help, NEVER deploy or destroy state."
  ],
  "pitfalls": [
    "Forgetting `.PHONY` on `test` or `build` when a folder with that name exists, causing `make` to silently do nothing.",
    "Using spaces instead of tabs in a `Makefile`, causing `missing separator` errors.",
    "Making `make` default to `deploy` or `clean` so an accidental bare `make` mutates production."
  ],
  "checklist": [
    "Clean `justfile` or `Makefile` with self-documenting `help` default target.",
    "All non-file targets declared `.PHONY` (Makefile) and strict shell flags enabled.",
    "Consistent project verbs (`setup`, `dev`, `lint`, `test`, `build`, `clean`).",
    "Verified execution of `help`, `lint`, and `test` targets."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
