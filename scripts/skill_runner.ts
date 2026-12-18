import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
