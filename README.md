# skill-installer

A skill that lets you install, remove, and list AI assistant skills from local paths or GitHub repositories — directly from within Claude Code or Gemini CLI.

## Installation

### 1. Clone this repository

```bash
git clone https://github.com/your-username/skill-installer.git
cd skill-installer
```

### 2. Run the install script

```bash
bash install.sh
```

You will be prompted to choose your target:

```
Where do you want to install skill-installer?
  1) ~/.claude  (Claude Code)
  2) ~/.gemini  (Gemini CLI)

Enter choice [1 or 2]:
```

The skill will be copied to `~/.claude/commands/` or `~/.gemini/commands/` depending on your choice.

### 3. Restart your AI assistant CLI

After installation, restart Claude Code or Gemini CLI to pick up the new skill. You can then verify it's available by running `/commands`.

---

## Usage

Once installed, use the `/skill-installer` command inside your AI assistant:

| Command | Description |
|---|---|
| `/skill-installer <path>` | Install a skill from a local file or folder |
| `/skill-installer <repo-url>` | Install skills from a GitHub repo URL |
| `/skill-installer add <user/repo>` | Shorthand for GitHub install |
| `/skill-installer remove <skill-name>` | Remove an installed skill |
| `/skill-installer list` | List all installed skills |

### Examples

```
/skill-installer add anthropics/claude-code-skills
/skill-installer https://github.com/user/my-skills
/skill-installer ~/my-skills/summarizer
/skill-installer remove summarizer
/skill-installer list
```

Skills are installed to `~/.claude/skills/`.

---

## Skill format

A skill is either:

- **A folder** containing a `SKILL.md` file (recommended)
- **A `.skill` file**
- **A legacy `.md` file**

This repository uses the folder format — the `skill-installer/` directory contains `SKILL.md`.
