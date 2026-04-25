# learning-toolkit

A Claude Code plugin that turns every session into a structured learning experience.

## What's included

### Slash commands (skills)

| Command | What it does |
|---|---|
| `/explain-concept` | Explains any technical concept with a definition, everyday analogy, practical example, mini-exercise, and comprehension check |
| `/daily-review-card` | At end of day, generates a colour-coded revision card (🔴 Beginner / 🟡 Intermediate / 🟢 Mastered) saved to `~/learning-cards/` |
| `/check-jargon` | Scans any text for unexplained technical terms and suggests plain-language definitions |

### Automatic hook

A `PostToolUse` hook fires after every file write and runs a jargon scan in the background.
Results are injected back as context — **the flow never blocks**.

---

## Installation

### Prerequisites
- [Claude Code](https://claude.ai/code) installed
- Windows 10 / 11

### One command

**Option A — PowerShell (recommended):**
```powershell
git clone https://github.com/hajar/learning-toolkit.git
cd learning-toolkit
.\install.ps1
```

**Option B — double-click:**
```
install.bat
```

The installer does two things:
1. Copies the three skill files to `~/.claude/commands/`
2. Merges the jargon hook into `~/.claude/settings.json` (safe merge — never overwrites existing settings)

After install, **restart Claude Code** or open `/hooks` to activate the hook.

---

## Usage

```
/explain-concept          walk through any technical topic step by step
/daily-review-card        generate your end-of-day revision summary
/check-jargon             manually scan any text for unexplained jargon
```

---

## File structure

```
learning-toolkit/
├── plugin.json                  ← metadata (name, version, author)
├── README.md
├── LICENSE
├── install.ps1                  ← PowerShell installer
├── install.bat                  ← Batch wrapper (calls install.ps1)
└── commands/
    ├── explain-concept.md       ← skill definition
    ├── daily-review-card.md     ← skill definition
    └── check-jargon.md          ← skill definition
```

---

## License

MIT — see [LICENSE](LICENSE)

## Author

Hajar · errajim063@gmail.com
