# Standardizing Project Commands with Justfile and Makefile Targets (Chuẩn hóa lệnh dự án đa nền tảng với Justfile và Makefile)

> **Category / Danh mục:** Workflow Automation & Scripting | **Repository:** `vbc-official/aut-makefile-justfile-task-runner` | **License:** MIT

- **EN:** Creates cross-platform, self-documenting Justfile and Makefile task runners with `.PHONY` guards, strict shell settings, parameter support, and consistent `dev`, `test`, `lint`, and `build` targets.
- **VI:** **Chuẩn hóa lệnh dự án đa nền tảng với Justfile và Makefile** - Tạo bộ chạy tác vụ Justfile và Makefile tự giải thích, chạy đa nền tảng với khai báo .PHONY, cấu hình shell nghiêm ngặt, hỗ trợ tham số và các lệnh chuẩn dev, test, lint, build.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Standardizing Project Commands with Justfile and Makefile Targets** (**Chuẩn hóa lệnh dự án đa nền tảng với Justfile và Makefile**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Replacing long, tribal README copy-paste commands with a single `just test` or `make dev` entrypoint.
- Standardizing workflows across polyglot repos (Node, Python, Go, Docker) so every project shares the same task verbs.
- Fixing broken Makefiles caused by missing `.PHONY`, space-vs-tab errors, or Windows PowerShell incompatibilities.
- Adding a self-documenting `help` default target that lists all available commands and descriptions.

**Sample Prompts (EN / VI):**
- *"Use `aut-makefile-justfile-task-runner` to execute Standardizing Project Commands with Justfile and Makefile Targets for my current project."*
- *"Áp dụng skill `aut-makefile-justfile-task-runner` (Chuẩn hóa lệnh dự án đa nền tảng với Justfile và Makefile) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Standardizing Project Commands with Justfile and Makefile Targets."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Choose `justfile` (`just`) for modern cross-platform task running (Windows/macOS/Linux, `.env` loading, positional args), or `Makefile` when zero-install POSIX `make` is required.
- In `Makefile`, declare every non-file target under `.PHONY`, set `.ONESHELL:`, and use tabs (never spaces) for recipes.
- Make the default target (`help` or `just --list`) non-destructive and self-documenting.
- Keep recipes thin: delegate complex multi-line logic to tested scripts in `scripts/` rather than cramming bash hacks into Make.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Runner Choice** | `justfile` (`just`), GNU `Makefile`, or both (a `Makefile` shim or primary `justfile`). |
| **Target Operating Systems** | Linux/macOS only, or Windows PowerShell + Linux/macOS cross-platform support. |
| **Standard Project Verbs** | Required commands (`setup`, `dev`, `lint`, `fmt`, `test`, `build`, `clean`, `deploy`). |
| **Environment Loading** | Whether `.env` should be loaded automatically (`set dotenv-load` in justfile) and required tool checks. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Runner Choice": "<`justfile` (`just`), GNU `Makefile`, or both (a >",
  "Target Operating Systems": "<Linux/macOS only, or Windows PowerShell + Linux/>",
  "Standard Project Verbs": "<Required commands (`setup`, `dev`, `lint`, `fmt`>",
  "Environment Loading": "<Whether `.env` should be loaded automatically (`>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Define Standard Target Vocabulary
  - Standardize top-level targets: `help` (default), `setup`/`install`, `dev`, `lint`, `fmt`, `test`, `build`, and `clean`.
  - Add brief `##` (Makefile) or `#` (justfile) doc comments above each target so `make help` / `just --list` renders cleanly.

### Step 2: Configure Strict Execution and Cross-Platform Shell
  - In `justfile`, enable `set dotenv-load := true` and `set windows-shell := ["powershell.exe", "-NoLogo", "-Command"]` if Windows is supported.
  - In `Makefile`, set `SHELL := /usr/bin/env bash`, `.SHELLFLAGS := -eu -o pipefail -c`, and `.DELETE_ON_ERROR:`.

### Step 3: Add Phony Declarations and Parameter Guards
  - In `Makefile`, add `.PHONY:` for all task targets so a file named `test` or `build` never shadows the command.
  - In `justfile`, use typed/defaulted recipe parameters (e.g. `test filter="":`) instead of awkward `ARGS=` env workarounds.

### Step 4: Delegate Complex Logic to Scripts
  - Keep recipes to 1-5 clear lines; call `./scripts/...` for anything needing loops, traps, or conditionals.
  - Use `@` prefix (or `just` `@recipe`) only for echo/banner lines so failing commands remain visible.

### Step 5: Test All Targets on Clean Environment
  - Run `make help` / `just --list` and verify every documented target executes cleanly.
  - Verify `clean` removes only build/cache artifacts and never deletes `.env` or source files.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Makefile `.PHONY` rule: if a directory `docs/` or `build/` exists, `make build` will print `'build' is up to date` unless `.PHONY: build` is declared.
- Makefile variable escaping: literal shell `$` inside a Makefile recipe MUST be doubled (`$$VAR`).
- Justfile recipe guard: use `set fallback := true` in nested directories if subprojects should inherit root recipes.
- Safe default target: running bare `make` or `just` with no arguments should print help, NEVER deploy or destroy state.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Forgetting `.PHONY` on `test` or `build` when a folder with that name exists, causing `make` to silently do nothing.
- [!] Using spaces instead of tabs in a `Makefile`, causing `missing separator` errors.
- [!] Making `make` default to `deploy` or `clean` so an accidental bare `make` mutates production.

### Verification Checklist
- [ ] Clean `justfile` or `Makefile` with self-documenting `help` default target.
- [ ] All non-file targets declared `.PHONY` (Makefile) and strict shell flags enabled.
- [ ] Consistent project verbs (`setup`, `dev`, `lint`, `test`, `build`, `clean`).
- [ ] Verified execution of `help`, `lint`, and `test` targets.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/aut-makefile-justfile-task-runner.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\aut-makefile-justfile-task-runner` (Windows) or `~/.gemini/config/plugins/aut-makefile-justfile-task-runner` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/aut-makefile-justfile-task-runner/` into `.agents/skills/aut-makefile-justfile-task-runner` or `.claude/skills/aut-makefile-justfile-task-runner`.

### Repository Layout / Cấu trúc tệp
```text
aut-makefile-justfile-task-runner/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/aut-makefile-justfile-task-runner/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
