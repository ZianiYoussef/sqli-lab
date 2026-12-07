# 🧪 SQL Injection Lab — Attack & Understand

A small, self-contained hacking lab you can run on your own machine in two minutes.
It spins up a **deliberately vulnerable web app** and an **attacker box with the tools
pre-installed**, so you can practise SQL injection end to end: find it, exploit it,
dump the database, and crack the stolen hashes.

Built for students and anyone learning web application security.

---

## ⚠️ Read this first — legal & safety

- This lab is for **education on systems you own**. Only ever attack the target in
  this lab, or systems you have **explicit written permission** to test. Attacking
  anything else is illegal.
- The target is **bound to `127.0.0.1` (localhost) on purpose** — it is not exposed to
  your network or the internet. **Do not change this** to expose it.
- The target app is *intentionally insecure*. Never put real data in it, and don't
  run it on a production or internet-facing server.

---

## 🏗️ Architecture

```
          docker network: labnet (isolated)
   ┌──────────────────────────────────────────────┐
   │                                                │
   │   ┌────────────┐            ┌───────────────┐  │
   │   │  attacker  │  ─────────▶│   juiceshop   │  │
   │   │  (Kali +   │   attacks  │  (vulnerable  │  │
   │   │   tools)   │            │   web app)    │  │
   │   └────────────┘            └───────┬───────┘  │
   │                                     │          │
   └─────────────────────────────────────┼──────────┘
                                          │ 127.0.0.1:3000
                                     ┌────▼────┐
                                     │   you   │  browser
                                     └─────────┘
```

Two containers on a private Docker network. You browse the target from your host;
the attacker container runs the tools against it.

---

## 📋 Prerequisites

- [Docker](https://docs.docker.com/get-docker/) and Docker Compose (included with
  Docker Desktop).
- ~2 GB free disk, a few minutes for the first build.

---

## 🚀 Quick start

```bash
git clone https://github.com/ZianiYoussef/sqli-lab.git
cd sqli-lab
docker compose up -d --build
```

- **Target app:** open http://localhost:3000 in your browser.
- **Attacker box:** drop into its shell with:

```bash
docker exec -it attacker bash
```

From inside the attacker container, the target is reachable by name: `http://juiceshop:3000`

Tear everything down when you're done:

```bash
docker compose down
```

---

## 🎯 Challenges (try these yourself first)

1. **Auth bypass** — log in to the app as the administrator **without** a valid password.
2. **Find the injection** — one of the API parameters is SQL-injectable. Find it.
3. **Dump the data** — extract every user's email and password hash.
4. **Crack the hashes** — recover at least one plaintext password.
5. **Report it** — for each bug, write: what it is, how to reproduce, impact, and the fix.

Tools waiting for you in the attacker box: `sqlmap`, `nuclei`, `hashcat`, `john`.

---

## 💡 Walkthrough (spoilers)

<details>
<summary>1. Admin login bypass (manual SQL injection)</summary>

On the login page, use this as the **email** and anything as the password:

```
' OR 1=1--
```

The app builds its login query by concatenating your input straight into SQL. Your
input closes the string, adds an always-true condition, and comments out the password
check — so the database returns the first user (admin) and you're logged in.

**Fix:** use parameterised queries / prepared statements. Never concatenate user input
into SQL.
</details>

<details>
<summary>2 & 3. Find and dump with sqlmap</summary>

From inside the attacker container:

```bash
sqlmap -u "http://juiceshop:3000/rest/products/search?q=apple" \
  -p q --batch --level=5 --risk=3 --dbms=sqlite \
  --hex --dump -T Users -C email,password
```

Notes:
- A default scan may report "not injectable" — raise `--level`/`--risk`. Server `500`
  errors during a scan are a clue your input is reaching the database.
- `-C email,password` targets the useful columns; `--hex` fixes retrieval issues.

**Fix:** parameterised queries, least-privilege DB account, input validation.
</details>

<details>
<summary>4. Crack the hashes</summary>

The dumped passwords are **unsalted MD5** (32 hex characters) — a second vulnerability
on its own. Unsalted MD5 is fast to brute-force and vulnerable to rainbow tables.

Quick way: paste a hash into [CrackStation](https://crackstation.net).

Local way, in the attacker container:

```bash
echo '<hash-here>' > hash.txt
hashcat -m 0 -a 0 hash.txt /usr/share/wordlists/rockyou.txt
```

**Fix:** store passwords with a slow, salted algorithm — bcrypt, scrypt, or argon2.
</details>

---

## 🧰 What's inside

| Service     | What it is                                         |
|-------------|----------------------------------------------------|
| `juiceshop` | OWASP Juice Shop — intentionally vulnerable web app |
| `attacker`  | Kali Linux with `sqlmap`, `nuclei`, `hashcat`, `john` |

---

## 🙏 Credits

- **Target app:** [OWASP Juice Shop](https://owasp.org/www-project-juice-shop/) by
  Björn Kimminich and contributors (MIT License). This repo only orchestrates and
  teaches around it — all credit for the vulnerable app goes to the Juice Shop project.
- **Tooling:** [Kali Linux](https://www.kali.org/), [sqlmap](https://sqlmap.org/),
  [nuclei](https://github.com/projectdiscovery/nuclei), hashcat, John the Ripper.

## 📄 License

The lab orchestration and documentation in this repository are released under the
MIT License (see `LICENSE`). OWASP Juice Shop and the bundled tools retain their
own respective licenses.
