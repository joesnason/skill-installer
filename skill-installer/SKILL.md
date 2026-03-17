---
name: skill-installer
description: Install, remove, and list Claude Code/Gemini CLI skills from a local path or GitHub repository. Trigger this skill whenever the user wants to install a skill, add a skill from GitHub, remove a skill, or list installed skills. Usage: /skill-installer [path] or /skill-installer [repo url] or /skill-install [repo url]. Always use this skill when the user mentions installing, adding, removing, or listing skills — even if they phrase it casually like "add this skill" or "install from GitHub".
allowed-tools: Bash
---

# Skill Installer

Install, remove, and list Claude Code/Gemini CLI skills from local paths or GitHub repositories.

## Commands

- `/skill-installer <path>` — Install a skill from a local `.skill` file or skill folder
- `/skill-installer <repo-url>` — Install skills from a GitHub repo URL (e.g. `https://github.com/user/repo`)
- `/skill-installer add <user/repo>` — Shorthand to install from GitHub
- `/skill-installer remove <skill-name>` — Remove an installed skill
- `/skill-installer list` — Show all installed skills

## Parsing the input

Determine the operation from the user's input:

- If the argument starts with `https://github.com/` or `http://github.com/`, treat it as a **GitHub URL install**
- If the argument matches `user/repo` format (no spaces, contains `/`), treat it as a **GitHub shorthand install**
- If the argument looks like a file path (starts with `/`, `~/`, `./`, or ends with `.skill`) or points to an existing directory, treat it as a **local path install**
- If the subcommand is `add`, `remove`, or `list`, dispatch accordingly
- If nothing is clear, ask the user to clarify

The skills installation directory is: `~/.claude/skills/`

---

## Installing from a local path

The user provides a path to a `.skill` file or a skill directory (a folder containing `SKILL.md`).

1. Resolve the full path (expand `~` and relative paths as needed).

2. **If it's a `.skill` file:**
   - Determine the skill name from the filename (without `.skill`)
   - Copy the file to `~/.claude/skills/<skill-name>.skill`
   - If a file with that name already exists, warn the user and overwrite

3. **If it's a directory containing `SKILL.md`:**
   - The directory name is the skill name
   - Copy the entire directory to `~/.claude/skills/<skill-name>/`
   - If that directory already exists, warn the user and overwrite (use `cp -r`)

4. Report the installed skill name and confirm success.

---

## Installing from GitHub

The user provides either a full GitHub URL or a `user/repo` shorthand.

1. Parse the repo URL. Normalize both formats:
   - `https://github.com/user/repo` → `user=user`, `repo=repo`
   - `user/repo` → same

2. Clone the repo into a temp directory:
   ```bash
   TMP_DIR=$(mktemp -d)
   git clone --depth 1 https://github.com/<user>/<repo> "$TMP_DIR" 2>&1
   ```
   If the clone fails, show a clear error and stop.

3. Find installable skills in the cloned repo. Look for:
   - `.skill` files anywhere in the repo: `find "$TMP_DIR" -name "*.skill"`
   - Skill directories (folders containing `SKILL.md`): `find "$TMP_DIR" -name "SKILL.md" -not -path "$TMP_DIR/SKILL.md"`
   - Legacy `.md` skill files (excluding README, CHANGELOG, LICENSE, CONTRIBUTING):
     ```bash
     find "$TMP_DIR" -maxdepth 1 -name "*.md" \
       ! -iname "README.md" ! -iname "CHANGELOG.md" \
       ! -iname "LICENSE.md" ! -iname "CONTRIBUTING.md"
     ```

4. For each skill found, install it:
   - `.skill` file → copy to `~/.claude/skills/<name>.skill`
   - Skill directory → copy entire folder to `~/.claude/skills/<name>/`
   - Legacy `.md` file → copy to `~/.claude/skills/<name>.md`
   - If a skill with the same name already exists, warn and overwrite

5. Clean up the temp directory:
   ```bash
   rm -rf "$TMP_DIR"
   ```

6. Report each installed skill by name.

---

## Removing a skill

1. Check for the skill in `~/.claude/skills/` in this order:
   - `~/.claude/skills/<skill-name>.skill`
   - `~/.claude/skills/<skill-name>/` (directory)
   - `~/.claude/skills/<skill-name>.md`
2. If found, delete it and confirm removal
3. If not found, tell the user and suggest running `list` to see what's installed

---

## Listing installed skills

1. Run:
   ```bash
   ls ~/.claude/skills/
   ```
2. For each entry:
   - `.skill` files → show name without extension
   - Directories → show directory name (these are folder-based skills)
   - `.md` files → show name without extension (legacy format)
3. If nothing is installed, say so

---

## Output format

Keep responses concise. After any install or remove operation, show a brief confirmation:

```
Installed: skill-name
  Source: ~/.claude/skills/skill-name.skill
```

Or for multiple skills from a repo:

```
Installed 3 skills from user/repo:
  - skill-one
  - skill-two
  - skill-three
```
