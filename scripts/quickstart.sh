#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="249"
SKILL_SLUG="aut-makefile-justfile-task-runner"
REPO_URL="https://github.com/vbc-official/aut-makefile-justfile-task-runner.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Runner Choice" "`justfile` (`just`), GNU `Makefile`, or both (a `Makefile` shim or primary `justfile`)."
  printf '  - %s: %s\n' "Target Operating Systems" "Linux/macOS only, or Windows PowerShell + Linux/macOS cross-platform support."
  printf '  - %s: %s\n' "Standard Project Verbs" "Required commands (`setup`, `dev`, `lint`, `fmt`, `test`, `build`, `clean`, `deploy`)."
  printf '  - %s: %s\n' "Environment Loading" "Whether `.env` should be loaded automatically (`set dotenv-load` in justfile) and required tool checks."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Clean `justfile` or `Makefile` with self-documenting `help` default target."
  printf '%s\n' "2. [ ] All non-file targets declared `.PHONY` (Makefile) and strict shell flags enabled."
  printf '%s\n' "3. [ ] Consistent project verbs (`setup`, `dev`, `lint`, `test`, `build`, `clean`)."
  printf '%s\n' "4. [ ] Verified execution of `help`, `lint`, and `test` targets."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Define Standard Target Vocabulary"
  printf '   - %s\n' "Standardize top-level targets: `help` (default), `setup`/`install`, `dev`, `lint`, `fmt`, `test`, `build`, and `clean`."
  printf '   - %s\n' "Add brief `##` (Makefile) or `#` (justfile) doc comments above each target so `make help` / `just --list` renders cleanly."
  printf '%s\n' "2. Configure Strict Execution and Cross-Platform Shell"
  printf '   - %s\n' "In `justfile`, enable `set dotenv-load := true` and `set windows-shell := ['powershell.exe', '-NoLogo', '-Command']` if Windows is supported."
  printf '   - %s\n' "In `Makefile`, set `SHELL := /usr/bin/env bash`, `.SHELLFLAGS := -eu -o pipefail -c`, and `.DELETE_ON_ERROR:`."
  printf '%s\n' "3. Add Phony Declarations and Parameter Guards"
  printf '   - %s\n' "In `Makefile`, add `.PHONY:` for all task targets so a file named `test` or `build` never shadows the command."
  printf '   - %s\n' "In `justfile`, use typed/defaulted recipe parameters (e.g. `test filter='':`) instead of awkward `ARGS=` env workarounds."
  printf '%s\n' "4. Delegate Complex Logic to Scripts"
  printf '   - %s\n' "Keep recipes to 1-5 clear lines; call `./scripts/...` for anything needing loops, traps, or conditionals."
  printf '   - %s\n' "Use `@` prefix (or `just` `@recipe`) only for echo/banner lines so failing commands remain visible."
  printf '%s\n' "5. Test All Targets on Clean Environment"
  printf '   - %s\n' "Run `make help` / `just --list` and verify every documented target executes cleanly."
  printf '   - %s\n' "Verify `clean` removes only build/cache artifacts and never deletes `.env` or source files."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Makefile `.PHONY` rule: if a directory `docs/` or `build/` exists, `make build` will print `'build' is up to date` unless `.PHONY: build` is declared."
  printf '  * %s\n' "Makefile variable escaping: literal shell `$` inside a Makefile recipe MUST be doubled (`$$VAR`)."
  printf '  * %s\n' "Justfile recipe guard: use `set fallback := true` in nested directories if subprojects should inherit root recipes."
  printf '  * %s\n' "Safe default target: running bare `make` or `just` with no arguments should print help, NEVER deploy or destroy state."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
