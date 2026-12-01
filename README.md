# 🛡️ VektorSec — Linux Quick Start

**Linux x64 build (Ubuntu / Debian / Kali)** · version **1.2.8** · **trial edition** · PentestDB @ Developer By Raysiya

> ⚠️ **Authorized testing only.** VektorSec is for penetration tests you are allowed to
> perform (work inside an agreed scope), CTF / boot2root labs and systems you own. Using it
> against systems you have no written permission to test is illegal, and you are responsible
> for everything you run. See §10 below.

This page is the short version: **assemble the parts → install → first login → license**.
The complete walkthrough (database options, offline machines, every troubleshooting case,
update, uninstall, **admin password reset**) is in **[INSTALL.md](./INSTALL.md)**.

---

## 🆕 What is new in 1.2.8

| Area | What changed |
|---|---|
| **Linux package** | Ships as a single `tar.gz` bundle: `install.sh` provisions Node.js 22, MongoDB 7.0 and Redis, creates the `vektorsec` system user, installs a **systemd** unit and opens the UI port — no Docker, no manual steps. |
| **Trial edition** | The free trial is counted **server-side** (not from the machine clock), so moving the system clock does not extend it. After it ends, paste a HWID-bound key on **/license**. |
| **Admin recovery** | New documented path to regain the built-in administrator: generate a **bcryptjs** hash and write it straight into MongoDB — [INSTALL.md §4.6](./INSTALL.md). No reinstall, no data loss. |
| **Report deliverable** | Workspace page → *Pentest report & logs* writes the client report (Markdown / HTML / JSON) plus every log file into one folder in a single action. |
| **Tamper-evident audit** | Merkle-chained audit log — findings keep a provable order, so an exported report can be defended. |
| **Browser + Racer agents** | Magnitude-compatible browser agent (VNC view) and parallel *Racer* agents for the same objective. |

---

## 📸 What it looks like

| Landing page — signed out | Landing page — signed in |
|---|---|
| <img src="pic/01-landing.jpg" width="430" alt="VektorSec landing page, signed out"> | <img src="pic/02-landing-signed-in.jpg" width="430" alt="VektorSec landing page after logging in"> |

| Agent session — Orchestrator + a live Kali shell over SSH | Practice targets — example lab list |
|---|---|
| <img src="pic/03-agent-session.jpg" width="430" alt="VektorSec agent session: orchestrator, Kali terminal over SSH, token balance"> | <img src="pic/04-practice-targets.jpg" width="430" alt="Example lab machine list used as practice targets"> |

> Screenshots from a real run. The images live in [`pic/`](pic/) — they are not needed to install.

---

## ⚡ TL;DR

```bash
# 1. Join the 18 parts back into one file and verify it
bash JOIN-linux.sh
#    (no bash? cat VektorSec-1.2.8-trial-linux-x64.tar.gz.0* > VektorSec-1.2.8-trial-linux-x64.tar.gz
#     sha256sum -c VektorSec-1.2.8-trial-linux-x64.tar.gz.sha256   -> must print OK)

# 2. Unpack
tar xzf VektorSec-1.2.8-trial-linux-x64.tar.gz
cd vektorsec-1.2.8

# 3. Install (needs sudo; installs Node 22 + MongoDB 7 + Redis if missing)
sudo bash install.sh

# 4. Open the UI in a browser
#    http://<this-host>:3001     (same machine: http://127.0.0.1:3001)

# 5. Log in, add your AI model, then check /license
```

- ✅ **No Docker** required.
- 🐧 **Ubuntu 20.04+ / Debian 11+ / Kali (x64)**, 4 GB RAM (8 GB recommended), ≥ 5 GB free disk.
- ⏳ **Free trial** runs from the server's clock — no key needed to start.
- ⚠️ **Ports 27017 (MongoDB), 6379 (Redis) and 8081 (backend) stay on `127.0.0.1`**; only 3001 is opened.
- 🧾 **Deliverable:** workspace page → *Pentest report & logs* → **Save to folder** (§6).

---

## 1. 🧠 What VektorSec is

VektorSec is an **agentic AI penetration-testing agent**. You describe the target and the scope;
the agent runs the loop by itself — **run a command on the attack box → read the output → reason
→ decide the next step → repeat** — until the objective is met or the session ends.

In plain terms: a pentester's assistant with **hands** (a shell on the exploit box), **tooling**
(nmap, ffuf, sqlmap, Burp, Caido, …), **memory** (workspaces, attack chains, knowledge base) and
**eyes** (browser agent, VNC). Your job is to set the target, approve risky actions and review
the evidence.

| Job | Typical use |
|---|---|
| Penetration testing (web / infra) | Port scanning, service enumeration, subdomain discovery, OWASP Top 10 checks, findings with evidence |
| CTF / boot2root | recon → exploit → privesc → flag, repeatable across runs |
| Red-team labs / practice | Try techniques and payloads, keep the attack chain as ordered steps |
| Audits that need proof | Tamper-evident audit log (Merkle chain) + Markdown / HTML / JSON report export |
| Several targets at once | One workspace per engagement, each with its own sessions, findings and reports |


## 2. 📦 What is in this folder

| File | What it is |
|---|---|
| `VektorSec-1.2.8-trial-linux-x64.tar.gz.001` … `.018` | The Linux x64 bundle, **split into 18 parts of 20 MiB** (≈ 356 MB total, last part smaller). All 18 are required. |
| `VektorSec-1.2.8-trial-linux-x64.tar.gz.sha256` | SHA-256 of the reassembled `tar.gz` — proves the download is intact. |
| `JOIN-linux.sh` | Join the parts and verify the hash in one step (Linux / macOS). |
| `JOIN.bat` | The same for Windows (`copy /b` + `certutil`). |
| `MANIFEST.txt` | Exact size of every part + the full-file hash — compare sizes when a part looks short. |
| `JOIN_README.txt` | How to join the parts, in Thai and English, plus the first-login steps. |
| `README.md` | This quick start. |
| `INSTALL.md` | Full guide: installation, configuration, verification, troubleshooting, **admin password reset**, update and uninstall. |
| `pic/` (`01-landing.jpg` … `04-practice-targets.jpg`) | The four screenshots used here — **not needed to install**. |

> **This repository ships the trial (Linux x64) bundle only.** The admin bundle is not
> distributed here. If you were given one, follow the same join procedure with its own file name.

**Nothing to join by hand?** Grab the single `tar.gz` from the vendor instead — the parts exist
only because GitHub caps a single file at 100 MB.

---

## 3. 💻 What the machine needs

| Item | Minimum | Notes |
|---|---|---|
| OS | Ubuntu 20.04+ / Debian 11+ / Kali (x64) | ARM is not supported |
| RAM | 4 GB (8 GB recommended) | More if the attack box runs on the same host |
| Free disk | ≥ 5 GB | App + MongoDB + Redis + your engagement data |
| Internet | Once, for the dependencies | `install.sh` downloads Node 22 / MongoDB 7 / Redis; use `--no-deps` to reuse what you have |
| Rights | `sudo` / root | Needed to create the `vektorsec` user and the systemd unit |
| Docker | Not required | Only for the optional Sandbox / Kali container |
| AI model access | One API key | VektorSec brings the agent, **not** the model |

---

## 4. 🚀 Install and first login (about 15 minutes)

### Step 1 — Join the parts and verify

```bash
# inside the folder that holds the 18 parts
bash JOIN-linux.sh
```

Expected tail of the output:

```
Rebuilt: VektorSec-1.2.8-trial-linux-x64.tar.gz (373133727 bytes)
Checking SHA-256 ...
VektorSec-1.2.8-trial-linux-x64.tar.gz: OK
```

On Windows double-click **`JOIN.bat`** — it prints the same expected hash
`98801D5F88F907A7AEEF21FFC58E855755EFE4AFE01C222F5960C0042D2FAF8A`.

A `FAILED` line means one part is truncated: compare its size with `MANIFEST.txt` and download
that part again. **Do not install while the hash does not match.**

### Step 2 — Unpack and install

```bash
tar xzf VektorSec-1.2.8-trial-linux-x64.tar.gz
cd vektorsec-1.2.8
sudo bash install.sh
```

`install.sh` performs, in order: install Node.js 22 (if needed) → install MongoDB 7.0 → install
Redis → create the `vektorsec` system user → copy the app to `/opt/vektorsec/app` → create
`/var/lib/vektorsec/{data,logs}` → install and enable the `vektorsec.service` systemd unit → open
the UI port in `ufw` → restart and poll `GET http://127.0.0.1:3001/api/ready` until it answers
`200` (up to 240 s) before reporting success.

| Flag | Effect |
|---|---|
| `--no-deps` | Reuse Node 22 / MongoDB / Redis that are already installed |
| `--port 8080` | Serve the UI on another port (default **3001**) |
| `--help` | Every option |

> **Kali / Debian 13:** if the MongoDB repository fails (`is not signed` / `SHA1 is not considered
> secure`), see [INSTALL.md §3.4](./INSTALL.md).

### Step 3 — Open the UI

Nothing is displayed on the machine itself — VektorSec is a **browser UI**:

```
http://<this-host>:3001          # from another machine on the LAN
http://127.0.0.1:3001            # on the host itself
```

Find every URL the installer detected:

```bash
sudo journalctl -u vektorsec -n 40 --no-pager
```


### Step 4 — Log in

- **Sign up** on the login screen — a normal `user` account, recommended for daily work.
- The built-in administrator `admin@vektorsec.local`. Its random password is printed **once**, on
  the very first boot, in the backend log:

```bash
sudo grep -i 'Temporary password' /var/lib/vektorsec/logs/backend.log
```

Keep that line. **If it is gone, or the admin account cannot be reached**, regenerate the password
directly in MongoDB — full procedure in **[INSTALL.md §4.6](./INSTALL.md)** (bcryptjs →
`db.users.updateOne` → restart). No reinstall, no data loss.

**If the login screen asks you to scan a QR code (2FA):** that is the secure default. On a
single-user host you can switch it off — add one line to `/var/lib/vektorsec/data/.env`, then
restart the service:

```bash
echo 'AUTH_REQUIRE_2FA_SETUP=0' | sudo tee -a /var/lib/vektorsec/data/.env
sudo systemctl restart vektorsec
```

Keep 2FA **on** if the host is shared, on a VPS, or reachable by other people.

### Step 5 — Add your AI model

**Settings → Models** → add a preset (provider + base URL + your API key) → assign it as the
**Orchestrator**. Optionally assign **Racers** (parallel agents) and a **Browser Agent** model.
Model usage is billed by your provider, not by VektorSec. If you skip this, sessions stop with
*"No model selected"*.

### Step 6 — Open the license page

Go to **/license**. It shows the state (trial, days left, licensed, expired) and your **Machine ID
(HWID)**. Nothing else is needed while the trial runs — see §5.

---

## 5. 🔑 Trial and licensing at a glance

| State | What happens |
|---|---|
| **No key yet** | The trial starts automatically on first launch, **counted from the server clock**, bound to the machine HWID. No key, no card, no e-mail. |
| **Trial running** | Everything works; a banner counts down before it ends. |
| **Trial over / invalid key** | Tool APIs answer `402 LICENSE_REQUIRED` and `/license` shows the activation panel. Login and the license page always stay reachable, so you can activate at any time. |
| **Key present** | Verified **offline** against the vendor's public key + HWID + expiry. A key for another machine, an expired key or a tampered file re-locks the app immediately (fail-closed). |

**How to activate**

1. Open **/license** → **Copy HWID**.
2. Send the HWID to the vendor ([Telegram @PentestDB](https://t.me/PentestDB)) with the package
   you want.
3. You receive a key that starts with **`VEKL1.`**.
4. Paste it into **License key** → **Activate license**.

**Renewals** (USDT or invoice, per your agreement): pay first, then send the transaction hash/TxID
**and** your HWID. The *Top Up* panel on `/license` assembles that message for you.

- **1 license = 1 machine.** Reinstalling on the same host keeps the HWID, so the same key keeps
  working; a new machine or a fresh OS install needs a new key.
- **Remove key** on `/license` unlinks the machine (useful before you hand a server over).
- Moving machines and trial rules: [INSTALL.md §6](./INSTALL.md).

---

## 6. 🧾 Hand the engagement over: report + logs

Everything an engagement produced is exported from the **workspace page**: open **Dashboard** (the
*Workspaces* list) → click your workspace → the deliverables cards sit under the session list. The
card **Pentest report & logs** writes the report and every log in one action:

1. Tick what you need — **Report** (pick **Markdown / HTML / JSON**) and/or **Logs**.
2. **Save to folder** → choose the destination.

The report is a **client deliverable, not a log dump**:

- **Result** block at the top: *Vulnerable — N finding(s) across X of Y tested target(s)* with the
  severity breakdown, *No vulnerabilities identified — 0 findings recorded*, or *Not tested yet* —
  VektorSec never claims a clean result it did not earn.
- **Findings by severity** table (critical / high / medium / low / informational + total).
- **Targets assessed** table: one row per target with sessions, finding count, highest severity and
  the verdict for that target, so in-scope hosts nobody scanned are visible instead of missing.

Scripted use: `GET /api/workspace/<workspaceId>/report?format=html&inline=1` and
`GET /api/workspace/<workspaceId>/logs` (session cookie required).

---

## 7. 📁 Where your data lives

| Path | Contents |
|---|---|
| `/opt/vektorsec/app` | The application (replaced on update). |
| `/var/lib/vektorsec/data/config.toml` | Server settings: ports, `MONGO_URI` / `REDIS_URL`, session secret, admin e-mail. Created on the first launch. |
| `/var/lib/vektorsec/data/.env` | Optional overrides (2FA, vendor-supplied commercial settings). |
| `/var/lib/vektorsec/data/license.key` | Your license key — this is your activation. |
| `/var/lib/vektorsec/data/` (MongoDB) | Workspaces, sessions, findings, reports. |
| `/var/lib/vektorsec/logs/backend.log` | Backend log (`:8081`) — the first place to look when something fails. |
| `/var/lib/vektorsec/logs/frontend.log` | UI gateway log (`:3001`). |
| `/etc/default/vektorsec` | Environment for the systemd unit (port, extra options). |

**Backup = copy `/var/lib/vektorsec` while the service is stopped.** Updating the app leaves this
folder alone; deleting it deletes your engagements.

---

## 8. ✅ Health check

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:3001            # UI gateway -> 200
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8081/api/ready  # backend    -> 200
ss -ltnp | grep -E ':(3001|8081|27017|6379)'                              # all four listening
sudo systemctl status vektorsec
```

| Port | Purpose | Bound to |
|---|---|---|
| 3001 | UI gateway — what the browser loads | `0.0.0.0` (firewall-controlled) |
| 8081 | Backend API | `127.0.0.1` |
| 27017 | MongoDB | `127.0.0.1` |
| 6379 | Redis | `127.0.0.1` |

Only **3001** should ever be reachable from other machines. Never expose 8081, 27017 or 6379.

---


## 9. 🧯 The problems everybody hits

| Symptom | Cause | Fix |
|---|---|---|
| `JOIN-linux.sh` prints `SHA-256 mismatch` | A part downloaded short, or parts from another build got mixed in | Compare sizes with `MANIFEST.txt`, re-download that part — never mix parts from another release |
| `tar: Unexpected EOF` | The joined file is incomplete | Re-join after fixing the part |
| Login: **Gateway upstream error** | Backend down — MongoDB or Redis missing / unreachable | `sudo systemctl status vektorsec`; look for `ECONNREFUSED 27017` in `backend.log`; run `install.sh` again if the DB never installed |
| **Cannot log in as admin** / admin password lost | The admin password is random and printed only once | Reset it directly in MongoDB — **[INSTALL.md §4.6](./INSTALL.md)** |
| A QR code asks for 2FA at login | Secure default of the backend | Scan it once, or `AUTH_REQUIRE_2FA_SETUP=0` in `/var/lib/vektorsec/data/.env` + restart (§4) |
| `402 LICENSE_REQUIRED` in the tools | Trial ended, or the key does not match this machine | `/license` → paste a valid key for **this** HWID |
| Banner: *"trial data is not valid"* | Trial record edited, or the server clock moved backwards | The trial cannot be repaired — activate a key |
| `EADDRINUSE` on 8081 / 3001 | Another instance is already running | `sudo systemctl restart vektorsec`; `ss -ltnp` to find the owner |
| App starts but no model | No preset / no orchestrator assigned | Settings → Models (§4, Step 5) |
| MongoDB install fails on Kali / Debian 13 | Repository signature changed (`SHA1 is not considered secure`) | [INSTALL.md §3.4](./INSTALL.md) |
| Works, then fails after a reboot | The service is not enabled | `sudo systemctl enable --now vektorsec` |

The full list — offline machines, database restarts, configuration, update and uninstall — is in
**[INSTALL.md §9](./INSTALL.md)**.

---

## 10. 🔐 Security, licensing and EULA

- **License:** Business Source License 1.1 (Licensor PentestDB, Change Date **2030-11-01**) plus
  the EULA shown by the installer. No copying, reselling, sublicensing, patching, repacking or key
  sharing; one key per machine.
- **Your data stays with you:** engagements live in the local MongoDB on your host; the vendor does
  not receive engagement data. Keep API keys in Settings/Vault, never in chat.
- **Integrity:** the offline license check, the HWID binding and the trial anti-tamper are part of
  the licence terms — editing or resetting them is a licence violation and the app reports *"trial
  data is not valid"*.
- **Authorization is yours:** Scope Guard and the approve-before-run controls are safety rails, not
  a legal permission. You must be allowed to test the target.

---

## 11. 📞 Support

| Channel | Use it for |
|---|---|
| [Telegram @PentestDB](https://t.me/PentestDB) | Purchase, renewal, HWID/key issues, installation help |
| [GitHub PentestDB](https://github.com/PentestDB) | Release notes and public documentation |
[FACEBOOK PAGE]([https://github.com/PentestDB](https://www.facebook.com/vektorsecpentestdb/)) | Release notes and public documentation |

When you write, include:

1. the version (shown in `/license` and Settings) and the SHA-256 of the file you installed;
2. your **HWID** (`/license` → *Copy HWID*);
3. the last ~200 lines of the backend log (`sudo journalctl -u vektorsec -n 200 --no-pager`).

---

**VektorSec 1.2.8 (trial, Linux x64)** · SHA-256 of the bundle:
`98801D5F88F907A7AEEF21FFC58E855755EFE4AFE01C222F5960C0042D2FAF8A`

---
