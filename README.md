# Void Trader (`app-voidtrader`)

An interstellar sector trading strategy door game inspired by classic TradeWars 2002, built for **Bifrost MeshBBS** over LoRa mesh networks.

---

## 🚀 Features

* **Interstellar Galaxy:** Multi-sector star map with planetary ports, asteroid belts, and stardocks.
* **Commodity Market:** Dynamic supply & demand marketplace (Ore, Organics, Equipment, Medicine).
* **Vessel Customization:** Upgradable ships with shields, photon torpedoes, cargo holds, and warp drives.
* **Pirate Encounters & Colonization:** Turn-based space pirate encounters and planetary base building.
* **Persistent Mesh Universe:** Daily energy turns and persistent galactic state backed by Bifrost `db` API.

---

## 🛠️ Local Development & Testing

Test and play Void Trader locally without a running BBS server or radio hardware:

```bash
# Launch interactive local test runner
./scripts/dev.sh

# Run headless verification check (for CI / automated testing)
./scripts/dev.sh --headless
```

### Interactive Controls
* `Tab` / `Shift+Tab`: Move between buttons and input fields
* `Enter`: Select option or submit order
* `Esc` / `Ctrl+C`: Exit runner

---

## 📦 Publishing & Catalog Release

To publish or update a release in the official **[`bifrost-bbs/app-catalog`](https://github.com/bifrost-bbs/app-catalog)**:

```bash
./scripts/publish-app.sh
```

---

## 📥 Installation on a Live BBS

Install directly via the **Heimdall App Store**, or clone into your Bifrost server:

```bash
git clone https://github.com/bifrost-bbs/app-voidtrader apps/voidtrader
```

Then add `"voidtrader"` to `enabled` under `[apps]` in `config.toml`.

---

## 📚 Documentation & Guidelines

* [Bifrost Lua App Development Guide](https://github.com/bifrost-bbs/bifrost/blob/main/docs/Lua_App_Development_Guide.md)
* [Agent Development Guidelines (AGENTS.md)](./AGENTS.md)
* [Official Bifrost Organization](https://github.com/bifrost-bbs)
