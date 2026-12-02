# 🛠️ VektorSec — Installation & Setup Guide

**Linux x64 build (Ubuntu / Debian / Kali)** · version **1.2.8** · **trial edition** · PentestDB @ Developer By Raysiya

> ⚠️ **Authorized testing only.** Use VektorSec only against systems you own or are
> contractually permitted to test. You are responsible for your actions.
>
> Short version of this document: **[README.md](./README.md)**.

This guide covers everything after you receive the bundle: joining the parts, installation,
the local database, first login, **admin password reset**, model configuration, licensing,
verification, troubleshooting, updating and uninstalling.

---

## 📑 Contents

1. [Requirements](#1--requirements)
2. [Join the parts, verify and install](#2--join-the-parts-verify-and-install)
3. [The local database (MongoDB + Redis)](#3--the-local-database-mongodb--redis)
4. [First launch: accounts, 2FA and the AI model](#4--first-launch-accounts-2fa-and-the-ai-model)
   - 4.6 [**Admin password reset (MongoDB)**](#46--admin-password-reset-mongodb--bcryptjs) ← *locked out of admin? start here*
5. [Verify the installation](#5--verify-the-installation)
6. [License, trial and activation](#6--license-trial-and-activation)
7. [Configuration you can change yourself](#7--configuration-you-can-change-yourself)
8. [Files, folders and ports](#8--files-folders-and-ports)
9. [Troubleshooting](#9--troubleshooting)
10. [Update, uninstall, move to another machine](#10--update-uninstall-move-to-another-machine)
11. [Security, licensing and EULA](#11--security-licensing-and-eula)
12. [Support](#12--support)

---

## 1. 📋 Requirements

| Item | Minimum | Notes |
|---|---|---|
| OS | Ubuntu 20.04+ / Debian 11+ / Kali (x64) | ARM is not supported |
| Architecture | `x86_64` only | `uname -m` must print `x86_64` |
| RAM | 4 GB (8 GB recommended) | More if the attack box runs on the same host |
| Free disk | ≥ 5 GB | App ≈ 700 MB + MongoDB/Redis ≈ 700 MB + engagement data |
| Internet | Once, for the dependencies | `install.sh` downloads Node 22 / MongoDB 7 / Redis — use `--no-deps` to skip |
| Rights | `sudo` / root | Creates the `vektorsec` user, `/opt/vektorsec`, `/var/lib/vektorsec` and the systemd unit |
| Docker | Not required | Only for the optional Sandbox / Kali container |
| AI model access | One API key | VektorSec brings the agent, **not** the model |

---

## 2. 📥 Join the parts, verify and install

### 2.1 Join the 18 parts

```bash
cd /path/to/the/folder/with/the/parts
bash JOIN-linux.sh
```

```
Rebuilt: VektorSec-1.2.8-trial-linux-x64.tar.gz (373124755 bytes)
Checking SHA-256 ...
VektorSec-1.2.8-trial-linux-x64.tar.gz: OK
```

Manual equivalent (identical result — the parts must be concatenated in name order):

```bash
cat VektorSec-1.2.8-trial-linux-x64.tar.gz.0* > VektorSec-1.2.8-trial-linux-x64.tar.gz
sha256sum -c VektorSec-1.2.8-trial-linux-x64.tar.gz.sha256
```

Expected hash: `8C594373D83A43AE9679611AEFF233006563498E8A1CECCEB033788F1640E0BC`

Windows: double-click **`JOIN.bat`** (`copy /b` + `certutil`), then copy the `tar.gz` to the
Linux host.

> `FAILED` / `SHA-256 mismatch` means at least one part is truncated or belongs to a different
> build. Compare each file with `MANIFEST.txt` and re-download the short one. **Never install
> while the hash does not match** — a truncated archive fails halfway through unpacking and
> leaves a half-installed app.

### 2.2 Unpack and install

```bash
tar xzf VektorSec-1.2.8-trial-linux-x64.tar.gz
cd vektorsec-1.2.8
sudo bash install.sh
```

`install.sh` runs these stages and stops on the first failure:

1. Checks the OS / architecture and that it is running as root.
2. Installs **Node.js 22** if a compatible one is not present.
3. Installs **MongoDB 7.0** and **Redis**, and starts both.
4. Creates the `vektorsec` system user and group.
5. Copies the application to `/opt/vektorsec/app`.
6. Creates `/var/lib/vektorsec/{data,logs}` and applies the right ownership.
7. Installs and enables `vektorsec.service` (systemd, auto-start on boot).
8. Opens the UI port in `ufw` (if ufw is active).
9. Restarts the service and polls `GET http://127.0.0.1:3001/api/ready` for up to **240 s**;
   only a `200` is reported as success.

| Flag | Effect |
|---|---|
| `--no-deps` | Use an existing Node 22 / MongoDB / Redis instead of installing them |
| `--port 8080` | Serve the UI on another port (default **3001**) |
| `--help` | Every option |

### 2.3 Know your install folder

| Path | What lives there |
|---|---|
| `/opt/vektorsec/app` | The application (replaced on update) |
| `/var/lib/vektorsec/data` | Config, `.env`, `license.key`, MongoDB files |
| `/var/lib/vektorsec/logs` | `backend.log`, `frontend.log` |
| `/etc/default/vektorsec` | Environment used by the systemd unit |


## 3. 🗄️ The local database (MongoDB + Redis)

### 3.1 Installed by `install.sh` (default)

```bash
sudo systemctl status mongod
sudo systemctl status redis-server     # on some images: redis
ss -ltnp | grep -E ':(27017|6379)'
```

Both must be listening on **127.0.0.1** only.

### 3.2 Keep using servers you already run

Edit `/etc/default/vektorsec` and point the app at your instances, then restart:

```bash
sudoedit /etc/default/vektorsec
# MONGO_URI=mongodb://127.0.0.1:27017/vektorsec
# REDIS_URL=redis://127.0.0.1:6379
sudo systemctl restart vektorsec
```

Then set `--no-deps` on the next `install.sh` run so it stops trying to install its own.

### 3.3 Offline machines

`install.sh` needs internet once. On an air-gapped host:

1. On a machine with internet, run `sudo bash install.sh` once to collect the packages, **or**
   pre-download the MongoDB 7 `.deb`/`.tgz` and the Node 22 binary for your distro.
2. Copy the packages to the target.
3. Install the dependencies by hand, then run `sudo bash install.sh --no-deps`.

### 3.4 Troubleshooting this step

| Symptom | Cause | Fix |
|---|---|---|
| `MongoDB 7.0 repository ... is not signed` / `SHA1 is not considered secure` | Kali / Debian 13 dropped SHA1 repo signatures | Import the MongoDB 7 key with SHA-256: `curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc \| sudo gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg`, then re-run `install.sh` |
| `mongod` exits immediately | Missing `libcurl4`, wrong CPU, or data-dir permissions | `sudo journalctl -u mongod -n 50`; check `/var/lib/vektorsec/data` ownership |
| `27017` not listening after reboot | Service not enabled | `sudo systemctl enable --now mongod` |
| Redis not found | Package is `redis` on some images | `sudo apt install redis` then `sudo systemctl enable --now redis` |

---

## 4. 👤 First launch: accounts, 2FA and the AI model

### 4.1 Launch

```bash
sudo systemctl status vektorsec
sudo journalctl -u vektorsec -n 40 --no-pager
```

On a cold start the backend (`:8081`) and the UI gateway (`:3001`) need a few seconds. Then open
`http://<this-host>:3001` in a browser — there is **no desktop window** on the server.

### 4.2 Accounts

| Path | What to do |
|---|---|
| **Sign up** on the login screen | Creates a normal `user` account with your e-mail and password. Recommended for daily work. |
| **Administrator** | `admin@vektorsec.local` is seeded on the very first launch. Its random password is printed **once** in the backend log. |

```bash
sudo grep -i 'Temporary password' /var/lib/vektorsec/logs/backend.log
```

Notes:

- The log line appears only on the first boot. Keep the password somewhere safe — this build has
  **no in-app password change screen** for the built-in admin, so a lost password is recovered
  with **[§4.6](#46--admin-password-reset-mongodb--bcryptjs)**.
- To choose the password up front instead: stop the service, set `[admin] password` in
  `/var/lib/vektorsec/data/config.toml`, and start it again — this only takes effect while **no**
  admin account exists yet. An existing admin is never overwritten.

### 4.3 Two-factor authentication (2FA)

The backend default is to **require TOTP enrolment**: after the password, a QR code appears — scan
it with Google Authenticator, Authy or 1Password and enter the 6-digit code once.

On a single-user host you can sign in with e-mail + password only:

```bash
echo 'AUTH_REQUIRE_2FA_SETUP=0' | sudo tee -a /var/lib/vektorsec/data/.env
sudo systemctl restart vektorsec
```

Remove that line to get the QR flow back. Keep 2FA **on** if the host is shared, on a VPS, or
reachable by other people.

### 4.4 Configure the AI model (required before the first engagement)

VektorSec ships the agent, not the model. You bring a provider key:

1. **Settings → Models**.
2. Add a preset: provider (**OpenAI**, **Anthropic**, or **OpenAI-compatible** with a base URL),
   model name, and your API key.
3. Assign it as **Orchestrator** (the agent that plans and decides).
4. Optional: **Racers** (parallel agents for the same objective) and a **Browser Agent** model.
   The Browser Agent only lists Magnitude-compatible presets; for MiniMax use provider
   *OpenAI-Compatible* with base URL `https://api.minimax.io/v1`.
5. Save. Usage is billed by your provider — VektorSec does not proxy or resell model tokens.

If you skip this, sessions stop with *"No model selected"* / a *Configure Models* prompt.

### 4.5 Other settings worth knowing

| Tab | Purpose |
|---|---|
| **My Account** | Your profile details |
| **Billing** | Plan / license information |
| **Capabilities** | CLI tools and Python packages available on the exploit box |
| **Agent Behavior** | Turn limits, approval policy (human-in-the-loop), safety rails |
| **SSH / Exploit Box** | The Linux box the agent runs commands on (password or private key) |
| **Burp Suite**, **Caido**, **Mythic C2** | Integrations for those tools |
| **Browser Agent** | Display/VNC settings of the headless browser |
| **MCP Access** | Model Context Protocol endpoints |

The UI switches between **Thai and English** at any time from the language selector.

---

### 4.6 Admin password reset (MongoDB / bcryptjs)

> **Use this when** you cannot sign in as `admin@vektorsec.local`: the *Temporary password* line is
> gone from the log, the password was never recorded, or the previous administrator left.
>
> This writes a new password **straight into MongoDB**. Nothing is reinstalled and no engagement
> data is touched — only the `password` field of that one user document.

| Field | Value |
|---|---|
| Target account | `admin@vektorsec.local` |
| Database / port | `vektorsec` on MongoDB `127.0.0.1:27017` |
| Collection | `users` |
| Hash algorithm | **bcryptjs**, 10 salt rounds (`$2b$10$…`) |

Run every command on the VektorSec host as a user that can reach `127.0.0.1:27017` (root/sudo).

#### Step 1 — Generate a bcrypt hash for the new password

```bash
# temporary scratch folder + bcryptjs
mkdir -p /tmp/pw-gen && cd /tmp/pw-gen
npm init -y >/dev/null 2>&1 && npm install --no-save bcryptjs >/dev/null 2>&1

# print the hash for the new password (replace NewPass123! with yours)
node -e 'const b=require("bcryptjs");console.log(b.hashSync(process.argv[1],10))' 'NewPass123!'
```

The output is one line starting with `$2b$10$` — for example:

```
$2b$10$dUcPIksrPdtk365AD8hMt.PJateBnmU8qO2/aadqkh95UTezfQpPC
```

Copy it exactly. Inside **single quotes** bash leaves `$2b` / `$10` alone; with double quotes the
shell expands them and the hash is corrupted.

> No npm / no internet on this host? `bcryptjs` is also bundled with the app:
> `cd /opt/vektorsec/app && node -e 'const b=require("bcryptjs");console.log(b.hashSync(process.argv[1],10))' 'NewPass123!'`

#### Step 2 — Write the hash into MongoDB

```bash
mongosh mongodb://127.0.0.1:27017/vektorsec --eval '
db.users.updateOne(
  { email: "admin@vektorsec.local" },
  { $set: { password: "$2b$10$dUcPIksrPdtk365AD8hMt.PJateBnmU8qO2/aadqkh95UTezfQpPC" } }
);
'
```

Expected: `{ acknowledged: true, matchedCount: 1, modifiedCount: 1 }`

- `matchedCount: 0` → the e-mail differs in this database. List the accounts first:
  `mongosh mongodb://127.0.0.1:27017/vektorsec --eval 'db.users.find({}, {email:1, role:1}).toArray()'`
- Keep the whole `--eval` argument in **single quotes** exactly as shown, otherwise `$2b`, `$10`
  and the rest are expanded by the shell.

#### Step 3 — Clean up and restart the service

```bash
cd /opt/vektorsec && rm -rf /tmp/pw-gen
sudo systemctl restart vektorsec
```

The restart drops every existing session, so an old cookie cannot keep you logged in.

#### Step 4 — Verify and sign in

```bash
# the account still exists and the hash is in place (password field omitted from the output)
mongosh mongodb://127.0.0.1:27017/vektorsec --eval '
printjson(db.users.findOne({ email: "admin@vektorsec.local" }, { password: 0 }))'
```

Then open `http://<this-host>:3001`, sign in as `admin@vektorsec.local` with the new password.
If a QR code appears, 2FA is still enforced — see §4.3.

**Notes**

- This is an **operator recovery** procedure on a host you own; it is not a way around licensing.
  The trial and the license state are separate from the admin password and are unaffected by it.
- Prefer a long, unique password and store it in your password manager — the build has no in-app
  change-password screen for this account.
- Anyone with `mongosh` access to the database can do this, so keep `27017` bound to `127.0.0.1`
  and never open it in the firewall.

---

## 5. ✅ Verify the installation

```bash
curl -s -o /dev/null -w 'UI      %{http_code}\n' http://127.0.0.1:3001
curl -s -o /dev/null -w 'backend %{http_code}\n' http://127.0.0.1:8081/api/ready
ss -ltnp | grep -E ':(3001|8081|27017|6379)'
sudo systemctl status vektorsec --no-pager
sudo journalctl -u vektorsec -n 30 --no-pager
```

Both `curl` lines must print `200`. What the backend logged on startup is the fastest way to see a
missing database, a port clash or a licence problem.

---

## 6. 🔑 License, trial and activation

### 6.1 The trial

The trial starts on the first launch and is counted from the **server clock**, bound to the machine
HWID. Moving the system clock backwards does not extend it — the app reports *"trial data is not
valid"* and the trial cannot be repaired.

### 6.2 Activating a key

1. Open `/license` → **Copy HWID**.
2. Send the HWID to the vendor ([Telegram @PentestDB](https://t.me/PentestDB)) with the package.
3. Paste the returned key (`VEKL1.…`) → **Activate license**.

The key is verified **offline** against the vendor's public key, the HWID and the expiry date. A
key for another machine, an expired key or a tampered file locks the tools immediately.

### 6.3 Renewal and top-up

Pay first (USDT or invoice), then send the transaction hash/TxID **and** your HWID. The *Top Up*
panel on `/license` builds that message for you. Verification is manual in this build.

### 6.4 Moving to another machine, reinstalling

- Reinstalling on the **same** host keeps the HWID, so the same key keeps working.
- A new machine or a fresh OS install needs a **new** key.
- **Remove key** on `/license` unlinks the machine before you hand the host over.
- Your data lives in `/var/lib/vektorsec` — copy it back after a reinstall to keep engagements.

---

## 7. ⚙️ Configuration you can change yourself

### 7.1 `config.toml` — server settings

`/var/lib/vektorsec/data/config.toml` (created on the first launch):

| Key | Meaning |
|---|---|
| `[server] port` | UI gateway port (default `3001`) |
| `[server] api_port` | Backend API port (default `8081`, keep on `127.0.0.1`) |
| `MONGO_URI` / `[mongo] uri` | MongoDB connection string |
| `REDIS_URL` / `[redis] url` | Redis connection string |
| `session_secret` | Session signing secret — **never share it** |
| `[admin] email` / `[admin] password` | Only honoured while no admin account exists |

### 7.2 `.env` — optional overrides

`/var/lib/vektorsec/data/.env`:

| Variable | Effect |
|---|---|
| `AUTH_REQUIRE_2FA_SETUP=0` | Skip mandatory TOTP enrolment (§4.3) |
| `LOG_LEVEL=debug` | Verbose backend logging (temporary, for support) |

After editing either file: `sudo systemctl restart vektorsec`.

---

## 8. 📂 Files, folders and ports

### 8.1 Everything on disk

| Path | Contents |
|---|---|
| `/opt/vektorsec/app` | Application (replaced on update) |
| `/var/lib/vektorsec/data/config.toml` | Server settings |
| `/var/lib/vektorsec/data/.env` | Optional overrides |
| `/var/lib/vektorsec/data/license.key` | License key |
| `/var/lib/vektorsec/data/` (MongoDB files) | Workspaces, sessions, findings, reports |
| `/var/lib/vektorsec/logs/backend.log` | Backend log (`:8081`) |
| `/var/lib/vektorsec/logs/frontend.log` | UI gateway log (`:3001`) |
| `/etc/default/vektorsec` | Environment for the systemd unit |
| `/etc/systemd/system/vektorsec.service` | The unit itself |

### 8.2 Ports

| Port | Purpose | Expected binding |
|---|---|---|
| 3001 | UI gateway (the browser) | `0.0.0.0`, firewall-controlled |
| 8081 | Backend API | `127.0.0.1` |
| 27017 | MongoDB | `127.0.0.1` |
| 6379 | Redis | `127.0.0.1` |

Open **only 3001** to your network: `sudo ufw allow 3001/tcp`.

---

## 9. 🧯 Troubleshooting

### 9.1 Start here

```bash
sudo systemctl status vektorsec
sudo journalctl -u vektorsec -n 100 --no-pager
ss -ltnp | grep -E ':(3001|8081|27017|6379)'
sudo systemctl status mongod redis-server
tail -50 /var/lib/vektorsec/logs/backend.log
```

### 9.2 Symptom → cause → fix

| Symptom | Cause | Fix |
|---|---|---|
| `SHA-256 mismatch` after `JOIN-linux.sh` | A part is truncated or from another build | Compare with `MANIFEST.txt`, re-download that part, re-join (§2.1) |
| `tar: Unexpected EOF` | Incomplete archive | Same as above |
| Login: **Gateway upstream error** | Backend down — MongoDB/Redis missing or unreachable | §3; look for `Secret MONGO_URI not found` / `ECONNREFUSED 27017` in `backend.log` |
| Login: wrong password for admin | The admin password was generated, not chosen | **§4.6** — reset it in MongoDB |
| Admin account missing entirely | The seed ran with a different e-mail, or the DB was replaced | `mongosh … 'db.users.find({},{email:1,role:1}).toArray()'`, then §4.6 |
| A QR code appears at login | Mandatory TOTP enrolment (default) | Scan once, or `AUTH_REQUIRE_2FA_SETUP=0` in `data/.env` + restart (§4.3) |
| Tools answer `402 LICENSE_REQUIRED` | Trial over, or the key does not match this HWID | `/license` → activate a key for this machine (§6.2) |
| *"This key cannot be used on this machine"* | Key issued for another HWID, or truncated on paste | Copy the whole key (`VEKL1.…`), confirm the HWID you sent |
| Banner: *"trial data is not valid"* | Trial record edited, or the clock moved backwards | The trial cannot be repaired — activate a key |
| No `logs` folder | The backend never started successfully | `journalctl -u vektorsec`; re-run `install.sh` |
| `EADDRINUSE` on 8081 / 3001 | Another instance is already running | `ss -ltnp`; stop the owner, `sudo systemctl restart vektorsec` |
| App starts but no model | No preset / no orchestrator assigned | §4.4 |
| Works, then fails after a reboot | Unit not enabled / database not enabled | `sudo systemctl enable --now vektorsec mongod redis-server` |
| UI loads but every page is empty | Redis unreachable (sessions/cache) | `sudo systemctl restart redis-server`; check `REDIS_URL` |

### 9.3 Collecting a support bundle

```bash
out=/root/vektorsec-support.txt
{ echo '=== systemctl ==='; systemctl status vektorsec --no-pager
  echo '=== ports ===';      ss -ltnp | grep -E ':(3001|8081|27017|6379)'
  echo '=== backend.log ==='; tail -200 /var/lib/vektorsec/logs/backend.log
  echo '=== journal ===';     journalctl -u vektorsec -n 200 --no-pager
} > $out 2>&1
```

Send that file with your **HWID**, the app version and the SHA-256 of the bundle. It contains log
lines, not your engagement data — but skim it before sending.

---

## 10. 🔄 Update, uninstall, move to another machine

### 10.1 Update to a newer version

```bash
# join + verify the new bundle first (§2.1), then:
tar xzf VektorSec-<new-version>-trial-linux-x64.tar.gz
cd vektorsec-<new-version>
sudo bash install.sh          # overwrites /opt/vektorsec/app
```

`/var/lib/vektorsec` (data, license, logs) is **not** touched, so engagements and the license
survive the upgrade.

### 10.2 Uninstall

```bash
sudo systemctl disable --now vektorsec
sudo rm -f /etc/systemd/system/vektorsec.service /etc/default/vektorsec
sudo systemctl daemon-reload
sudo rm -rf /opt/vektorsec
# data (engagements, license) — only if you really mean it:
# sudo rm -rf /var/lib/vektorsec
sudo userdel vektorsec 2>/dev/null || true
```

### 10.3 Move to another machine

1. Note the **HWID** and request a new key (a key is bound to one machine).
2. Stop the service, copy `/var/lib/vektorsec` to the new host.
3. Run `sudo bash install.sh` there, then activate the new key.

---

## 11. 🔐 Security, licensing and EULA

- **License:** Business Source License 1.1 (Licensor PentestDB, Change Date **2030-11-01**) plus
  the EULA shown by the installer. No copying, reselling, sublicensing, patching, repacking or key
  sharing; one key per machine.
- **Data stays local:** engagements live in the MongoDB on your host; the vendor does not receive
  engagement data.
- **Integrity:** the offline license check, the HWID binding and the trial anti-tamper are part of
  the licence terms.
- **Exposure:** only port **3001** belongs on the network. 8081, 27017 and 6379 must stay on
  `127.0.0.1`; anyone who reaches 27017 can rewrite the admin password (§4.6).
- **HTTPS:** put nginx or Caddy in front of 3001 if the UI is reachable from untrusted networks.
- **Authorization is yours:** Scope Guard and the approval controls are safety rails, not a legal
  permission.

---

## 12. 📞 Support

| Channel | Use it for |
|---|---|
| [Telegram @PentestDB](https://t.me/PentestDB) | Purchase, renewal, HWID/key issues, installation help |
| [GitHub PentestDB](https://github.com/PentestDB) | Release notes and public documentation |

Include the version, the **HWID**, the SHA-256 of the bundle and the support bundle from §9.3.

---

**VektorSec 1.2.8 (trial, Linux x64)** · SHA-256 of the bundle:
`8C594373D83A43AE9679611AEFF233006563498E8A1CECCEB033788F1640E0BC`

---
