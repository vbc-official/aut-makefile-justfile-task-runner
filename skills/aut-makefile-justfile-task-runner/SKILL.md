---
name: aut-makefile-justfile-task-runner
description: >-
  Use when: Replacing long, tribal README copy-paste commands with a single `just test` or `make dev` entrypoint. Creates cross-platform, self-documenting Justfile and Makefile task runners with `.PHONY` guards, strict shell settings, parameter support, and consistent `dev`, `test`, `lint`, and `build` targets. Produces: Clean `justfile` or `Makefile` with self-documenting `help` default target. | Kích hoạt khi cần: Chuẩn hóa lệnh dự án đa nền tảng với Justfile và Makefile - Tạo bộ chạy tác vụ Justfile và Makefile tự giải thích, chạy đa nền tảng với khai báo .PHONY, cấu hình shell nghiêm ngặt, hỗ trợ tham số và các lệnh chuẩn dev, test, lint, build..
---

# Standardizing Project Commands with Justfile and Makefile Targets (Chuẩn hóa lệnh dự án đa nền tảng với Justfile và Makefile)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Workflow Automation & Scripting | **Repository:** `vbc-official/aut-makefile-justfile-task-runner`
> **VI Summary:** Tạo bộ chạy tác vụ Justfile và Makefile tự giải thích, chạy đa nền tảng với khai báo .PHONY, cấu hình shell nghiêm ngặt, hỗ trợ tham số và các lệnh chuẩn dev, test, lint, build.

## 1. When to Use / Khi nào kích hoạt
- Replacing long, tribal README copy-paste commands with a single `just test` or `make dev` entrypoint.
- Standardizing workflows across polyglot repos (Node, Python, Go, Docker) so every project shares the same task verbs.
- Fixing broken Makefiles caused by missing `.PHONY`, space-vs-tab errors, or Windows PowerShell incompatibilities.
- Adding a self-documenting `help` default target that lists all available commands and descriptions.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Choose `justfile` (`just`) for modern cross-platform task running (Windows/macOS/Linux, `.env` loading, positional args), or `Makefile` when zero-install POSIX `make` is required.
- In `Makefile`, declare every non-file target under `.PHONY`, set `.ONESHELL:`, and use tabs (never spaces) for recipes.
- Make the default target (`help` or `just --list`) non-destructive and self-documenting.
- Keep recipes thin: delegate complex multi-line logic to tested scripts in `scripts/` rather than cramming bash hacks into Make.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Runner Choice** | `justfile` (`just`), GNU `Makefile`, or both (a `Makefile` shim or primary `justfile`). |
| **Target Operating Systems** | Linux/macOS only, or Windows PowerShell + Linux/macOS cross-platform support. |
| **Standard Project Verbs** | Required commands (`setup`, `dev`, `lint`, `fmt`, `test`, `build`, `clean`, `deploy`). |
| **Environment Loading** | Whether `.env` should be loaded automatically (`set dotenv-load` in justfile) and required tool checks. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Makefile `.PHONY` rule: if a directory `docs/` or `build/` exists, `make build` will print `'build' is up to date` unless `.PHONY: build` is declared.
- Makefile variable escaping: literal shell `$` inside a Makefile recipe MUST be doubled (`$$VAR`).
- Justfile recipe guard: use `set fallback := true` in nested directories if subprojects should inherit root recipes.
- Safe default target: running bare `make` or `just` with no arguments should print help, NEVER deploy or destroy state.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Forgetting `.PHONY` on `test` or `build` when a folder with that name exists, causing `make` to silently do nothing.
- [!] Using spaces instead of tabs in a `Makefile`, causing `missing separator` errors.
- [!] Making `make` default to `deploy` or `clean` so an accidental bare `make` mutates production.

### Verification Checklist
- [ ] Clean `justfile` or `Makefile` with self-documenting `help` default target.
- [ ] All non-file targets declared `.PHONY` (Makefile) and strict shell flags enabled.
- [ ] Consistent project verbs (`setup`, `dev`, `lint`, `test`, `build`, `clean`).
- [ ] Verified execution of `help`, `lint`, and `test` targets.
