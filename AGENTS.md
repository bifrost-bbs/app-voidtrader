# Bifrost Lua Application Development Guidelines (AGENTS.md)

Welcome, AI Coding Assistant & App Developer! This document establishes constraints, standards, and procedures for building and publishing **Bifrost MeshBBS Lua Applications**.

---

## 1. Physical Constraints & Architecture

Bifrost BBS runs over extreme low-bandwidth LoRa mesh networks (250 bps – 5.4 kbps, MTU ~200 bytes, 1.0% duty-cycle).
* **Sandboxed Lua Engine:** Applications execute on the host server inside a hardened **`mlua` (Lua 5.4)** sandbox.
* **Resource Limits:** Heap memory limit: **512 KB**; CPU instruction limit: **500,000 instructions**.
* **Zero Raw System Access:** `io`, `os`, `package`, and raw file operations are blocked. Applications interact solely via host APIs (`term`, `session`, `db`, `log`, `http`).

---

## 2. Directory Structure & Manifest Standards

Each app repository must follow this layout:

```
├── manifest.toml        # Application metadata & asset declarations
├── main.lua             # Entry point (returns table with on_start(session))
├── helpers.lua          # Optional modular Lua submodules (via session.include)
├── assets/              # Static CP437 ANSI artwork, templates, menus
│   └── banner.ans       # 80x25 ANSI screen asset
├── scripts/             # Developer automation scripts
│   ├── dev.sh           # Launch local interactive test runner
│   ├── install-dev-tools.sh # Build & install bifrost-runner
│   └── publish-app.sh   # Automated catalog release & PR generator
├── AGENTS.md            # This agent rules file
├── README.md            # Developer tutorial & documentation
└── .gitignore           # Ignores runtime databases and cache
```

### `manifest.toml` Specification
```toml
[app]
id = "my_app"
name = "My App Name"
description = "Clear single-sentence description of the application"
author = "Your Callsign / Name"
version = "0.1.0"
entry_point = "main.lua"
category = "games" # games | messages | marketplace | utilities | sysop
icon = "🎮"

[[assets]]
name = "banner"
path = "assets/banner.ans"
```

---

## 3. Host API Quick Reference

### 3.1 Terminal Display & UI (`term`)
* `term.clear()` — Clear 80x25 screen and reset cursor to `(1, 1)`.
* `term.move_to(col, row)` — Move cursor (1-indexed, col: `1..80`, row: `1..25`).
* `term.set_color(fg, bg)` — Set 16-color ANSI palette (`0..15`).
* `term.print(text)` — Output text or CP437 characters.
* `term.render_asset(name)` — Render cached static ANSI asset with zero airtime.
* `term.render_template(name, params)` — Render asset with dynamic `{1}` or `%s` substitutions.
* `term.render_menu(csv_asset_name, [toggle])` — Render declarative CSV menu.
* `term.define_form(form_id, [f_fg, f_bg, s_fg, s_bg])` — Begin declarative form.
* `term.add_input_field(id, col, row, width, default)` — Single-line input field.
* `term.add_multiline_field(id, col, row, width, height, default)` — Multiline textarea.
* `term.add_submit_button(id, col, row)` — Submission button.
* `term.flush_form()` & `term.flush()` — Finalize and buffer output.

### 3.2 Session & Navigation (`session`)
* `session.callsign()` — User nickname (or `"RadioOperator"`).
* `session.node_id()` — 64-character hex Ed25519 identity key.
* `session.await_input(form_id_or_len, callback)` — Suspend execution until user submits.
* `session.load_app(app_id)` — Navigate to another BBS app (e.g. `"main_menu"`).
* `session.has_permission("admin")` — Check user capabilities.
* `session.include("module.lua")` — Load modular script within app directory.
* `session.time()` & `session.date_str()` — Unix epoch seconds and day identifier.
* `session.is_network_enabled()` — Check if Multi-BBS Net relaying is active.
* `session.get_network_nodes([query])` — Search global verified BBS directory.
* `session.start_relay_session(node_id)` — Tunnel to remote BBS.

### 3.3 Persistent Storage (`db`)
* `db.get(table, [key])` — Read Lua value/table or entire namespace.
* `db.set(table, [key], value)` — Store value/table (pass `nil` to delete).
* `db.keys(table)` — Array of all string keys in namespace.

### 3.4 Logging (`log`)
* `log.info(msg)`, `log.warn(msg)`, `log.error(msg)`, `log.debug(msg)` — Structured logs.

---

## 4. Development, Testing & Publishing Workflow

### Step 1: Run Local Interactive Test Runner
```bash
./scripts/dev.sh
```
* Interactive hotkey navigation: `Tab`/`Shift+Tab` to focus fields, `Enter` to submit, `Esc`/`Ctrl+C` to exit.
* Run non-interactive / headless CI check:
```bash
./scripts/dev.sh --headless
```

### Step 2: Commit Changes & Git Tag
```bash
git add .
git commit -m "feat: implement feature xyz"
git tag v0.1.0
git push origin main --tags
```

### Step 3: Publish / Update App Catalog
```bash
./scripts/publish-app.sh
```
* Generates catalog release entry from `manifest.toml`.
* Updates `app-catalog/catalog.json`.
* Submits PR to `bifrost-bbs/app-catalog`.
