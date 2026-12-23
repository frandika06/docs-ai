# docs-ai — AGENTS.md Rules for Vibe Coding with Any AI Coding Agent

Works with Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode, Oh My Pi (omp), Windsurf, Cline, Roo Code, Aider, Kiro and any other agent that can read an `AGENTS.md` file: the rules are plain Markdown, not tied to one tool.

AI coding agents are fast, but left on their own they skip planning, forget tests, reach for auto-increment IDs and sometimes commit things they shouldn't. **docs-ai** is a ready-to-use rulebook you drop into your project. Your agent reads it and works the way a careful senior engineer would: it plans first, tests before it says "done", keeps code organised by module, and builds security in from day one (OWASP, ISO 27001).

[![GitHub stars](https://img.shields.io/github/stars/frandika06/docs-ai?style=flat)](https://github.com/frandika06/docs-ai/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/frandika06/docs-ai?style=flat)](https://github.com/frandika06/docs-ai/network/members)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
![Version](https://img.shields.io/badge/version-2.6.0-green.svg)
[![Docs](https://img.shields.io/badge/docs-docs--ai.codingers.id-8b5cf6.svg)](https://docs-ai.codingers.id/)
![Works with](https://img.shields.io/badge/works%20with-any%20AI%20coding%20agent%20(AGENTS.md)-purple.svg)

> **Language:** [English](#english) · [Bahasa Indonesia](#bahasa-indonesia)
> **Website:** [docs-ai.codingers.id](https://docs-ai.codingers.id/): guides, the full rulebook reference and a short video, in English and Indonesian.
> Found it useful? A ⭐ helps other developers discover it. / Merasa terbantu? Beri ⭐ agar developer lain juga bisa menemukannya.

---

## English

### What is this?

`docs-ai` is a drop-in rulebook that makes AI coding agents (Claude Code, Codex, Gemini CLI, Cursor, Copilot, OpenCode, Oh My Pi (omp), Windsurf, Cline, Aider and any other CLI or IDE agent) work like a disciplined senior engineer inside your project. Agents that look for their own entry file (`CLAUDE.md`, `GEMINI.md`, `.cursor/rules`, …) get a one-line pointer to `AGENTS.md`, so every tool follows the same rules. Copy one folder, `ai-rules/`, into your project root. Agents read it, follow it, and write all their documentation into separate output folders. They never edit the rulebook itself.

Out of the box, every project gets:

- **A working contract** — clear rules for git, commits, releases, scope and honesty ([`ai-rules/AGENTS.md`](./ai-rules/AGENTS.md))
- **Security by default** — OWASP Top 10, OWASP API Security Top 10, OWASP ASVS Level 2 and ISO/IEC 27001:2022 Annex A controls, applied without being asked; OWASP Top 10 for LLM Applications for AI features; data protection law per project (e.g. UU PDP, GDPR)
- **Agent safety** — content in files and web pages is treated as data, not instructions; packages are verified before install (no hallucinated dependencies)
- **Enterprise data model** — UUID primary keys (no auto-increment IDs), soft delete, audit columns and an append-only audit trail
- **Abuse protection** — throttling and account lockout on login, API and public endpoints
- **Clean, consistent code** — module-first folder structure, grouped routes, layered architecture, file size limits, one API format, structured logging and error handling
- **Plan before code, QA before done** — every feature gets a written spec with acceptance criteria before coding; nothing is called done without tests and evidence
- **Complete features and solid UI/UX** — full CRUD, import/export, configurable settings, responsive and accessible interfaces
- **Living documentation** — planning, dev docs, production docs and reports that stay current as a side effect of work
- **Operations and reporting** — release SOP, staging rules, server operations, monthly and audit reports

### Quick start

```bash
# 1. Copy the rulebook into your project root
cp -r ai-rules/ /path/to/your-project/

# 2. Ask your agent, for example:
#    "Read ai-rules/AGENTS.md and set up this project for vibe coding.
#     Ask me what you need to know about the project."
```

The agent will create the root entry files (`AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore`), `dev-docs/ai/PROJECT_CONFIG.md`, `dev-docs/ai/STANDING_RULES.md`, and then the planning and documentation your scenario needs.

Or let your agent do the installation: send it [`INSTALL-FOR-AGENTS.md`](./INSTALL-FOR-AGENTS.md) (also at [docs-ai.codingers.id/install-for-agents.md](https://docs-ai.codingers.id/install-for-agents.md)) with a prompt like *"Follow this guide to install docs-ai in this project."* It shows you a plan first and does nothing until you approve it.

### Project layout

```
your-project/                 <- NOT a git repository
├── ai-rules/                 <- the rulebook (read-only for agents)
├── apps/                     <- code (monolith)            — git repo
│   or backend/ + frontend/   <- code (fullstack)           — two git repos
├── planning/                 <- PRD, architecture, database, modules, timeline
├── dev-docs/                 <- living dev docs; dev-docs/ai/ holds agent state
├── prod-docs/                <- server and operations docs; credentials/ holds secrets
├── reports/                  <- task, monthly, audit, maintenance, external reports
├── referensi-data/           <- your source documents (read-only for agents)
└── AGENTS.md, CLAUDE.md, README.md, .gitignore
```

Only the code folders are git repositories. This is fixed: the root is never a git repo or monorepo, and `ai-rules/` with all its outputs sits at the same level as the code folders, never inside them. Two `.gitignore` safety nets (root, and a block appended to every code repo) keep documentation and credentials out of git even if a folder is put in the wrong place. Agents also run a placement guard each session and check staged files before every commit.

### Scenarios

| # | Scenario | When | Example prompt |
|---|---|---|---|
| 1 | New project | no code yet | "I want to build an inventory system (Laravel monolith, MariaDB). Read `ai-rules/AGENTS.md`, interview me, then create the brief and planning." |
| 2 | Revamp 1:1 | rewrite one legacy app | "The old app is in `old_apps/legacy/` (read-only). Audit it, write the gap analysis, then plan the new system." |
| 3 | Merger N:1 | combine several apps | "Audit the three apps in `old_apps/`, find overlaps and propose a merger plan." |
| 4 | Adoption | existing app without docs-ai | "Adopt this project: read the code in `apps/`, reconcile it with any docs, fill `dev-docs/`. Do not change code yet." |
| 5 | Maintenance | app in production | "Set `MAINTENANCE_ACTIVE: true`. Start with a production backup, then work through the maintenance scope and report each item." |
| 6 | Docs migration | unstructured existing docs | "Migrate the docs in `docs/` and the wiki export into the docs-ai structure. Back up the originals first." |
| 7 | Server operations | managing servers, no code | "This workspace manages our servers. Onboard server `web-01` read-only and document it in `prod-docs/`." |
| 8 | Documents only | reports, proposals, presentations | "Draft the monthly report for this month from `reports/task/`, then produce the .docx from my template." |
| 9 | Stack upgrade | framework, runtime or database version upgrade | "Upgrade `apps/` from Laravel 10 to 12. Read the official upgrade guides, plan it one major version per step with a rollback point, and wait for my approval before changing code." |

More detail: [`ai-rules/README.md`](./ai-rules/README.md).

### Key rules at a glance

| Rule | Where |
|---|---|
| `main` = production, `dev` = development; other branches per `BRANCH_POLICY` | `ai-rules/workflow/01-git-branching.md` |
| Commit is not push — push, merge, release and deploy only on your explicit command | `ai-rules/AGENTS.md` §2.1 |
| No AI attribution in commits, PRs, tags or release notes | `ai-rules/workflow/02-commits.md` |
| Secrets only in `.env` (code) and `prod-docs/credentials/` (docs); never printed | `ai-rules/security/part-a-credential-management.md` |
| Security and data-model baseline always on; parameters tunable per project | `ai-rules/security/README.md`, `dev-docs/ai/PROJECT_CONFIG.md` |
| Your permanent decisions are written down, not left in agent memory | `dev-docs/ai/STANDING_RULES.md` |
| Documentation tiers T1/T2/T3 keep docs current without bloat | `ai-rules/workflow/06-documentation-sync.md` |
| Plan before code: features get a short spec first; large changes wait for your approval of the plan | `ai-rules/workflow/07-planning-gate.md` |
| One command checks placement, staged files and the branch they land on, secrets (also in unpushed commits), AI attribution, placeholders, doc freshness, remote sync and whether `ai-rules/` was edited; `check.sh selftest` proves each check fails where it must | `ai-rules/tools/check.sh` |
| QA before done: `PASS` only with evidence; `DONE` only when the Definition of Done is met | `ai-rules/testing/qa-gate.md` |

### Examples

See [`examples/`](./examples/README.md) for a filled-in fictional project: config, a short feature spec, a large plan with options and phases, a task report and a closing report. Do not copy `examples/` into your project.

### Customising for your project

Never edit `ai-rules/` inside a project — you lose easy upgrades and agents treat it as fixed. Instead:

- **Values** (project type, branch policy, lockout seconds, CSP mode, language, timezone, commands) → `dev-docs/ai/PROJECT_CONFIG.md`
- **Rules** ("always use formal language in the UI", "release only after 17:00") → `dev-docs/ai/STANDING_RULES.md`

To change the rulebook for everyone, fork this repository.

### Updating docs-ai

From v2.6.0 you no longer copy folders by hand. Ask your agent *"Update ai-rules to the latest version"*, or run it yourself from the project root:

```bash
bash ai-rules/tools/update.sh --check    # installed vs latest release
bash ai-rules/tools/update.sh            # show the plan (changes nothing)
bash ai-rules/tools/update.sh --yes      # apply it
```

The updater downloads the release from GitHub and checks it against its manifest. It stops if your `ai-rules/` has local edits, because those belong in `STANDING_RULES.md`. It keeps the old folder in `.artifacts/ai-rules-backup/` and lists the changelog entries you skipped. A major version (v2 → v3) needs `--allow-major`. `--rollback --yes` restores the previous folder, and `--repair --yes` restores an edited one. The updater touches nothing outside `ai-rules/` and never runs git. `check.sh version` tells you when a new release is out.

To move to v2.6.0 from an older v2.x, replace the folder by hand one last time.

### Upgrading from v1.x

v2.0.0 is a major release. The rulebook is now in English and several locations changed:

| v1.x | v2.0.0 |
|---|---|
| `ai-rules/reference/` | `referensi-data/` in the project root (template: `ai-rules/referensi-data-template/`) |
| `{apps}/docs/operations/` | prose → `prod-docs/docs/operations/`; configs and scripts → `{apps}/deploy/` |
| `reports/task/backend/`, `reports/task/frontend/` | `reports/task/YYYY-MM/` with a `repo:` field |
| `MAINTENANCE_ACTIVE` in `ai-rules/deployment/ssh-access.md` | `dev-docs/ai/PROJECT_CONFIG.md` |
| `ai-rules/TASK_REPORT_*.md` | `ai-rules/reports-templates/task-report-*.md` |
| `dev-docs/ai/AGENTS.md` | removed — root `AGENTS.md` is the only entry file |
| `Co-authored-by: {AI}` in commit format | forbidden |
| Merge step `git restore ../ai-rules ../dev-docs …` | removed — documentation is never in a repo |
| `dev-docs/ai/PROJECT_MENTAL_MODEL.md` | merged into `dev-docs/ai/PROJECT_CONTEXT.md` Section 7 |
| `dev-docs/ai/VERSION.md` | merged into `dev-docs/CHANGELOG.md` (current version, proposal, bump rules) |

Upgrade steps: replace `ai-rules/` with the new folder, then ask your agent: *"ai-rules was upgraded to v2. Read `ai-rules/AGENTS.md` and `README.md` (Upgrading from v1.x), create the missing root files and `PROJECT_CONFIG.md`/`STANDING_RULES.md`, and move existing outputs to the new locations. Do not change code."*

v1.4.0 (Indonesian) remains available under the [`v1.4.0` tag](https://github.com/frandika06/docs-ai/releases/tag/v1.4.0).

---

## Bahasa Indonesia

### Apa ini?

`docs-ai` adalah buku aturan siap pakai yang membuat agent AI coding (Claude Code, Codex, Gemini CLI, Cursor, Copilot, OpenCode, Oh My Pi (omp), Windsurf, Cline, Aider, dan agent CLI/IDE lainnya) bekerja seperti engineer senior yang disiplin di dalam project Anda. Agent yang mencari file masuknya sendiri (`CLAUDE.md`, `GEMINI.md`, `.cursor/rules`, …) cukup diberi satu baris penunjuk ke `AGENTS.md`, sehingga semua tool mengikuti aturan yang sama. Cukup salin satu folder, `ai-rules/`, ke root project. Agent membaca dan mematuhinya, lalu menulis semua dokumentasi ke folder output terpisah. Agent tidak pernah mengubah buku aturannya.

Setiap project otomatis mendapatkan:

- **Kontrak kerja** — aturan jelas untuk git, commit, rilis, batas scope, dan kejujuran ([`ai-rules/AGENTS.md`](./ai-rules/AGENTS.md))
- **Keamanan sebagai default** — OWASP Top 10, OWASP API Security Top 10, OWASP ASVS Level 2, dan kontrol ISO/IEC 27001:2022 Annex A, diterapkan tanpa perlu diminta; OWASP Top 10 for LLM Applications untuk fitur AI; hukum pelindungan data per project (mis. UU PDP, GDPR)
- **Keselamatan agent** — isi file dan halaman web diperlakukan sebagai data, bukan perintah; package diverifikasi sebelum dipasang (tidak ada dependency karangan)
- **Model data enterprise** — primary key UUID (tanpa ID auto-increment), soft delete, kolom audit, dan audit trail yang hanya bisa ditambah
- **Perlindungan dari penyalahgunaan** — throttling dan penguncian akun pada login, API, dan endpoint publik
- **Kode rapi dan konsisten** — struktur folder per modul, route yang dikelompokkan, arsitektur berlapis, batas ukuran file, satu format API, logging terstruktur dan penanganan error
- **Rencana sebelum kode, QA sebelum selesai** — setiap fitur punya spesifikasi tertulis dengan acceptance criteria sebelum dikodekan; tidak ada yang dinyatakan selesai tanpa test dan bukti
- **Fitur lengkap dan UI/UX yang baik** — CRUD lengkap, impor/ekspor, pengaturan yang bisa dikonfigurasi, antarmuka responsif dan aksesibel
- **Dokumentasi yang selalu hidup** — planning, dev docs, prod docs, dan laporan yang terus mutakhir sebagai efek samping pekerjaan
- **Operasional dan laporan** — SOP rilis, aturan staging, manajemen server, laporan bulanan dan audit

### Mulai cepat

```bash
# 1. Salin buku aturan ke root project
cp -r ai-rules/ /path/ke/project-anda/

# 2. Minta agent Anda, misalnya:
#    "Baca ai-rules/AGENTS.md dan siapkan project ini untuk vibe coding.
#     Tanyakan kepada saya apa saja yang perlu kamu ketahui tentang project ini."
```

Agent akan membuat file-file di root (`AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore`), `dev-docs/ai/PROJECT_CONFIG.md`, `dev-docs/ai/STANDING_RULES.md`, lalu planning dan dokumentasi yang dibutuhkan skenario Anda.

Atau biarkan agent yang memasang: kirimkan [`INSTALL-FOR-AGENTS.md`](./INSTALL-FOR-AGENTS.md) (juga ada di [docs-ai.codingers.id/install-for-agents.md](https://docs-ai.codingers.id/install-for-agents.md)) dengan prompt seperti *"Ikuti panduan ini untuk memasang docs-ai di project ini."* Agent menunjukkan rencananya lebih dulu dan tidak melakukan apa pun sebelum Anda setujui.

### Struktur project

```
project-anda/                 <- BUKAN repository git
├── ai-rules/                 <- buku aturan (hanya dibaca agent)
├── apps/                     <- kode (monolith)            — repo git
│   atau backend/ + frontend/ <- kode (fullstack)           — dua repo git
├── planning/                 <- PRD, arsitektur, database, modul, timeline
├── dev-docs/                 <- dokumentasi development; dev-docs/ai/ berisi status kerja agent
├── prod-docs/                <- dokumentasi server dan operasional; credentials/ berisi rahasia
├── reports/                  <- laporan task, bulanan, audit, maintenance, eksternal
├── referensi-data/           <- dokumen sumber dari Anda (hanya dibaca agent)
└── AGENTS.md, CLAUDE.md, README.md, .gitignore
```

Hanya folder kode yang menjadi repository git. Ini aturan baku: root tidak pernah menjadi repo git maupun monorepo, dan `ai-rules/` beserta semua luarannya berada di tingkat yang sama dengan folder kode, tidak pernah di dalamnya. Dua lapis `.gitignore` (di root, dan blok yang ditambahkan ke setiap repo kode) menjaga dokumentasi dan kredensial tetap di luar git walaupun ada folder yang salah tempat. Agent juga menjalankan placement guard di setiap sesi dan memeriksa file yang di-stage sebelum setiap commit.

### Skenario

| # | Skenario | Kapan | Contoh prompt |
|---|---|---|---|
| 1 | Project baru | belum ada kode | "Saya mau bikin sistem inventaris (Laravel monolith, MariaDB). Baca `ai-rules/AGENTS.md`, wawancarai saya, lalu buat brief dan planning." |
| 2 | Revamp 1:1 | tulis ulang satu aplikasi lama | "Aplikasi lama ada di `old_apps/legacy/` (read-only). Audit, buat gap analysis, lalu rencanakan sistem baru." |
| 3 | Merger N:1 | gabung beberapa aplikasi | "Audit tiga aplikasi di `old_apps/`, temukan fitur yang tumpang tindih, dan usulkan rencana penggabungan." |
| 4 | Adopsi | aplikasi existing tanpa docs-ai | "Adopsi project ini: baca kode di `apps/`, selaraskan dengan dokumen yang ada, isi `dev-docs/`. Jangan ubah kode dulu." |
| 5 | Maintenance | aplikasi sudah production | "Set `MAINTENANCE_ACTIVE: true`. Mulai dengan backup production, lalu kerjakan scope maintenance satu per satu dan laporkan tiap item." |
| 6 | Migrasi dokumen | dokumen lama belum terstruktur | "Migrasikan dokumen di `docs/` dan ekspor wiki ke struktur docs-ai. Backup dokumen asli dulu." |
| 7 | Manajemen server | mengelola server, tanpa kode | "Workspace ini untuk mengelola server kami. Daftarkan server `web-01` secara read-only dan dokumentasikan di `prod-docs/`." |
| 8 | Dokumen saja | laporan, proposal, paparan | "Susun laporan bulanan bulan ini dari `reports/task/`, lalu buat file .docx dari template saya." |
| 9 | Upgrade stack | naik versi framework, runtime, atau database | "Upgrade `apps/` dari Laravel 10 ke 12. Baca panduan upgrade resminya, rencanakan per satu versi mayor dengan titik rollback, dan tunggu persetujuan saya sebelum mengubah kode." |

Detail lengkap: [`ai-rules/README.md`](./ai-rules/README.md) (berbahasa Inggris).

### Aturan utama sekilas

| Aturan | Lokasi |
|---|---|
| `main` = production, `dev` = development; branch lain sesuai `BRANCH_POLICY` | `ai-rules/workflow/01-git-branching.md` |
| Commit bukan push — push, merge, rilis, dan deploy hanya atas perintah eksplisit Anda | `ai-rules/AGENTS.md` §2.1 |
| Tidak ada atribusi AI di commit, PR, tag, atau catatan rilis | `ai-rules/workflow/02-commits.md` |
| Rahasia hanya di `.env` (kode) dan `prod-docs/credentials/` (dokumen); tidak pernah ditampilkan | `ai-rules/security/part-a-credential-management.md` |
| Baseline keamanan dan model data selalu aktif; parameternya bisa diatur per project | `ai-rules/security/README.md`, `dev-docs/ai/PROJECT_CONFIG.md` |
| Keputusan permanen Anda dicatat di file, bukan hanya di memori agent | `dev-docs/ai/STANDING_RULES.md` |
| Tingkat dokumentasi T1/T2/T3 menjaga dokumen tetap mutakhir tanpa membengkak | `ai-rules/workflow/06-documentation-sync.md` |
| Rencana sebelum kode: fitur dibuatkan spesifikasi singkat dulu; perubahan besar menunggu persetujuan rencana dari Anda | `ai-rules/workflow/07-planning-gate.md` |
| Satu perintah memeriksa penempatan folder, file yang di-stage dan branch tujuannya, secret (juga di commit yang belum di-push), atribusi AI, placeholder, kesegaran dokumen, sinkron remote, dan apakah `ai-rules/` diubah; `check.sh selftest` membuktikan setiap pemeriksaan gagal di kasus yang seharusnya | `ai-rules/tools/check.sh` |
| QA sebelum selesai: `PASS` hanya dengan bukti; `DONE` hanya jika Definition of Done terpenuhi | `ai-rules/testing/qa-gate.md` |

### Contoh

Lihat [`examples/`](./examples/README.md) untuk contoh project fiktif yang sudah terisi: konfigurasi, spesifikasi fitur singkat, rencana besar dengan opsi dan fase, task report, dan closing report. Jangan salin `examples/` ke project Anda.

### Menyesuaikan untuk project Anda

Jangan mengubah `ai-rules/` di dalam project — upgrade jadi sulit dan agent menganggapnya baku. Sebagai gantinya:

- **Nilai** (tipe project, kebijakan branch, durasi lockout, mode CSP, bahasa, zona waktu, perintah) → `dev-docs/ai/PROJECT_CONFIG.md`
- **Aturan** ("selalu gunakan bahasa formal di UI", "rilis hanya setelah pukul 17.00") → `dev-docs/ai/STANDING_RULES.md`

Untuk mengubah buku aturan bagi semua project, fork repository ini.

### Memperbarui docs-ai

Mulai v2.6.0 Anda tidak perlu lagi menyalin folder secara manual. Minta agent *"Update ai-rules ke versi terbaru"*, atau jalankan sendiri dari root project:

```bash
bash ai-rules/tools/update.sh --check    # versi terpasang vs rilis terbaru
bash ai-rules/tools/update.sh            # tampilkan rencana (tidak mengubah apa pun)
bash ai-rules/tools/update.sh --yes      # terapkan
```

Updater mengunduh rilis dari GitHub dan mencocokkannya dengan manifest-nya. Kalau `ai-rules/` Anda pernah diubah, updater berhenti, karena aturan khusus project seharusnya ada di `STANDING_RULES.md`. Folder lama disimpan di `.artifacts/ai-rules-backup/`, dan updater menampilkan catatan perubahan versi yang terlewat. Untuk versi mayor (v2 → v3) perlu `--allow-major`. `--rollback --yes` mengembalikan folder sebelumnya, dan `--repair --yes` memulihkan folder yang telanjur diubah. Updater tidak menyentuh apa pun di luar `ai-rules/` dan tidak menjalankan git. `check.sh version` memberi tahu kalau ada rilis baru.

Untuk pindah ke v2.6.0 dari v2.x yang lebih lama, ganti folder secara manual untuk terakhir kalinya.

### Upgrade dari v1.x

v2.0.0 adalah rilis mayor. Buku aturan kini berbahasa Inggris dan beberapa lokasi berubah — lihat tabel di bagian [Upgrading from v1.x](#upgrading-from-v1x). Langkah upgrade: ganti folder `ai-rules/` dengan yang baru, lalu minta agent Anda: *"ai-rules sudah di-upgrade ke v2. Baca `ai-rules/AGENTS.md` dan bagian Upgrading from v1.x di README, buat file root dan `PROJECT_CONFIG.md`/`STANDING_RULES.md` yang belum ada, lalu pindahkan output lama ke lokasi baru. Jangan ubah kode."*

Versi v1.4.0 (berbahasa Indonesia) tetap tersedia di [tag `v1.4.0`](https://github.com/frandika06/docs-ai/releases/tag/v1.4.0).

---

## Changelog

- **v2.6.0** — Update without copying folders: `tools/update.sh` replaces `ai-rules/` with a released version when the owner asks (plan first, `--yes` to apply). It verifies the download against the new `MANIFEST.sha256`, stops on local edits, needs a flag for a major version or a downgrade, keeps a backup, and supports `--rollback` and `--repair`; `AGENTS.md` §0.3 allows this one whole-folder change. Stronger `check.sh`: code folders from `CODE_FOLDERS`, unknown repos reported, changes staged on `main`/`master` or a detached HEAD fail, key and credential files, `KEY=value` secrets, secrets and AI attribution in commits not pushed yet (new `attribution` check), `integrity` (edited `ai-rules/`) and `version` (newer release) checks. New `check.sh selftest`: 59 cases that must fail or must pass, run on Linux and macOS before every release.
- **v2.5.1** — Install guide for AI agents ([`INSTALL-FOR-AGENTS.md`](./INSTALL-FOR-AGENTS.md)): an agent given this file installs or upgrades docs-ai in the current project, covering empty folders, existing workspaces, single-repo projects and upgrades. It shows a plan and waits for approval, never pushes, and ends with the `check.sh guard` result. Documentation website at [docs-ai.codingers.id](https://docs-ai.codingers.id/). No rule changes.
- **v2.5.0** — Right-session check (`collaboration/README.md` §3.1): before the first change, agents look for signs that the work belongs to another workspace (document addressed to another agent, writes outside the project root, another project named, missing context) and ask "wrong chat?" with explicit options; access is not permission, writes outside the root need a confirmation naming the target, and the closing report gets an "Outside this project" line. Messages bind only their addressee. Fixes to v2.4.0: a behind branch with uncommitted changes now asks the owner (consistent with `AGENTS.md` §3.2), and `check.sh remote` suggests the real remote name.
- **v2.4.0** — Remote sync check (`workflow/01-git-branching.md` §3.1): every session, and before every commit where a platform, cloud agent or teammate pushes to the same branch, agents fetch and compare each code folder with its remote. Behind with a clean tree: fast-forward without asking (`git pull --ff-only`). Diverged or upstream deleted: stop and ask. Never rebase, merge or reset on their own. New `check.sh remote` (WARN behind, FAIL diverged; also in the default run), "Who else pushes" section in `STANDING_RULES`, and the sync result in the closing report. Pushing still needs the owner's command or `AUTO_SYNC_DEV`.
- **v2.3.0** — Versioned modules (`modules-template/README.md`): optional SemVer per module for modules procured or reported separately, or that replaced a standalone app; module changelog template mapped to app releases; release SOP steps; numbering continues from the predecessor app (1.x → 2.0.0); public landing page and old-domain redirect for merged apps.
- **v2.2.0** — Payment-stage documents (`reports-templates/procurement/progress-reports.md`): inception, interim and final reports and the operational manual, with progress measured on the provider's own work, schedules in implementation weeks, wording for documents read by auditors (true, evidenced, neutral, in scope) and internal client-confirmation notes. Gates now read exit status instead of piped output (`testing/qa-gate.md` §6), and destructive local database commands must verify the resolved database first (`testing/README.md` §3).
- **v2.1.0** — New scenario 9, Stack upgrade (`workflow/09-stack-upgrade.md`): in-place framework, runtime and database upgrades planned one major version per step, with official upgrade guides, a test baseline, one commit per step and a rollback point.
- **v2.0.0** — Rulebook rewritten in English; bilingual README. New: project root templates, `PROJECT_CONFIG` and `STANDING_RULES`, `workflow/` (branching, commits without AI attribution, release SOP, staging, working modes, documentation tiers), security baseline mapped to OWASP Top 10:2025, API Top 10, ASVS L2 and ISO/IEC 27001:2022 (Part R), database standards (UUID, soft delete, audit trail), feature and UI/UX standards, project structure standard, `server-ops/`, `collaboration/`, expanded `reports-templates/` (monthly, audit, external packages, procurement), `testing/uat.md`, planning gate (`workflow/07`, feature spec), QA gate and Definition of Done (`testing/qa-gate.md`), API standards and logging/error standards, coding-standards consolidated into 14 files, Security Part S (AI/LLM and agent safety, OWASP LLM Top 10 2025), privacy-law mapping (`PRIVACY_LAW`), edge/CDN/DNS rules, performance budget, `BRANCH_MAP` for client repositories, daily reports, `tools/check.sh` workspace checker, `examples/`, MIT license, `referensi-data/` convention, root-is-never-a-repo rule with two `.gitignore` safety nets, a per-session placement guard and a staged-files check before every commit. Fixed v1 contradictions (documentation vs git, mutable flags in read-only files, operations docs inside code folders).
- **v1.4.0** — Security overhaul, credential boundary rule, docs migration scenario.
- **v1.3.0** — `ai-rules/` as the single immutable source; sample prompts.
- **v1.2.0** — Bridge document, security Parts A–Q, operations templates, UI/UX rules, Postman templates.
- **v1.1.0** — Production server documentation (`prod-docs/`).
- **v1.0.0** — Initial release (New, Revamp, Merger, Adoption, Maintenance).

---

## Contact / Kontak

Feedback, ideas and questions are welcome. / Masukan, ide, dan pertanyaan sangat terbuka.

- **Threads:** [@frandikasepta](https://www.threads.com/@frandikasepta) — direct feedback to the author / masukan langsung ke pembuat
- **GitHub Issues:** [frandika06/docs-ai/issues](https://github.com/frandika06/docs-ai/issues) — bugs and rule proposals, so others can follow the discussion / laporan bug dan usulan aturan, agar diskusinya bisa diikuti pengguna lain

---

## License / Lisensi

[MIT](./LICENSE) © 2026 frandika. You may use, copy, modify and redistribute `ai-rules/` in personal and commercial projects; keep the copyright notice. / Anda boleh memakai, menyalin, mengubah, dan menyebarkan ulang `ai-rules/` untuk project pribadi maupun komersial; cantumkan pemberitahuan hak cipta.

---

<h3 align="center">FOLLOW / IKUTI</h3>
<p align="center">
<a href="https://www.threads.com/@frandikasepta" target="_blank" rel="noopener noreferrer">THREADS</a>
&nbsp;|&nbsp;<a href="https://www.instagram.com/codingers.id/" target="_blank" rel="noopener noreferrer">INSTAGRAM CODINGERS</a>
&nbsp;|&nbsp;<a href="https://www.facebook.com/codingers.id" target="_blank" rel="noopener noreferrer">FACEBOOK</a>
&nbsp;|&nbsp;<a href="https://codingers.id/" target="_blank" rel="noopener noreferrer">WEBSITE</a>
&nbsp;|&nbsp;<a href="https://github.com/codingersid/" target="_blank" rel="noopener noreferrer">GITHUB</a>
&nbsp;|&nbsp;<a href="https://s.id/komunitas-cid-24/" target="_blank" rel="noopener noreferrer">KOMUNITAS WA</a>
</p>
