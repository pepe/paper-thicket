# paper-thicket

The scaffold for papers.
A new paper is a clone of the current version of this repository, followed by one commit that fills in the templates.
Scripts are written in Janet; nothing beyond Janet's standard library and `git` is needed.

## Layout

| Path | Contents |
|---|---|
| `THICKET.md` | This file: what the scaffold is and how a paper is made from it |
| `AGENTS.md` | Rules for AI participants, inherited by every paper |
| `.gitignore`, `.gitattributes` | Git settings, inherited by every paper |
| `init.janet` | Fills the templates into a new paper |
| `words.janet` | Word count of a Markdown file: `janet words.janet paper.md` |
| `reading-edition.janet` | Reading edition PDF: `janet reading-edition.janet paper.md build/<name>.pdf` |
| `handout.janet` | Handout PDF of the report (A4) or of the slides (16:9): `janet handout.janet report\|slides [--ref <tag>] [--keep]` |
| `templates/` | The files `init.janet` renders into the paper's root |
| `extras/` | Optional templates that `init.janet` does not render; copy one into the paper when needed (`research-assistant-prompt.md`: a literature-search prompt with the provenance of its answers) |
| `skills/` | The `new-paper` and `review-paper` skills, one folder per agent |

Bibliographic metadata (title, subtitle, author, date, language, bibliography) goes in the YAML front matter of `paper.md`.
Workflow state (slug, kind, status, scaffold version, venue, submission and publication records) goes in `paper.jdn`.
Neither file repeats the other's fields.

## The naming rule

No scaffold file may share a path with a file that `init.janet` creates.
That is why the scaffold describes itself here and not in `README.md`.
A paper can then take tool updates with `git pull thicket main` without conflicts.
Papers keep `templates/`; do not delete it.

## Making a paper

The `/new-paper` skill does this. By hand:

1. `git clone ~/code/paper-thicket ~/papers/<slug>`
2. In the new folder: `git remote rename origin thicket`, then `git branch --unset-upstream`, so that a plain `git pull` or `git push` does not go to the scaffold.
3. In the new folder:

   ```
   janet init.janet --title "…" [--subtitle "…"] --slug <slug> --lang <language> --kind article|report|thesis --author "…" [--date YYYY-MM-DD]
   ```

   - `--slug` matches `^[a-z0-9]+(-[a-z0-9]+)*$`.
   - `--date` defaults to today, local time.
   - It refuses, writing nothing, if any target already exists.
   - It renders every file in `templates/` to the same path in the root, creates the empty folders `private/` and `build/`, and prints the files it wrote.
   - It does not commit and does not touch Git configuration or remotes.
4. One commit: `Initialize paper: <title>`.

Only the author commits to `main`, or a tool acting on his explicit instruction under his identity, with `Drafted-by:` naming the tool (for example, the initialization commit made by `/new-paper`).

Placeholders in templates: `{{title}}`, `{{subtitle}}`, `{{slug}}`, `{{author}}`, `{{language}}`, `{{kind}}`, `{{date}}`, `{{date_long}}` (`12 November 2026`) and `{{thicket_version}}` (the scaffold's commit).
`{{name}}` inserts plain text; `{{name|q}}` inserts a double-quoted string, valid both in YAML and in JDN.
An empty value drops the whole line, except for `{{name|q}}` in `.jdn` files, which renders as `nil`.
A line starting with `{{name=value}}` is kept, without the guard, only when the value matches; `{{name!=value}}` only when it does not (for example, `{{kind=thesis}}`).

### Kinds

- `article` and `report`: one paper, one repository.
- `thesis`: a thesis by publication. Its chapters are paper repositories, listed in the README by name and tag; `paper.md` holds the thesis's own text, the introduction and conclusion; `ledger.md` is the programme ledger, whose decisions may adopt decisions of a chapter's repository, named by repository and tag (for example, "adopts D-010 of dissertation-theme-report at proposal-2026-11-18").

### The paper's own remote

When the paper gets a repository of its own, add it as `origin` and make `main` track it:

- empty remote: `git remote add origin <url>`, then `git push -u origin main`;
- remote that already has `main`: `git remote add origin <url>`, `git fetch origin`, then `git branch -u origin/main main`.

Until then `main` has no upstream, and nothing defaults to `thicket`.

## Installing the skills

The `new-paper` skill runs the dialogue for making a paper.
The `review-paper` skill writes a review of a paper into its `reviews/` folder; for now it exists only for Claude Code.
Each agent has its own version:

- **Claude Code:** copy `skills/claude/new-paper/` to `~/.claude/skills/new-paper/`.
- **Codex:** follow the installation notes in `skills/codex/new-paper/`.
- **Copilot CLI:** follow the installation notes in `skills/copilot/new-paper/`.
- **Claude Code, `review-paper`:** copy `skills/claude/review-paper/` to `~/.claude/skills/review-paper/`.

The contract between the skills and the scaffold is `init.janet` as documented here.
The skills are only the dialogue on top of it; if they disagree, this file wins.

The copies in this repository are for others.
The author's own copies are managed in his accounts.
When a skill changes, both copies are updated.

## Updates

A paper takes scaffold updates with `git pull thicket main`, always naming the scaffold explicitly.
`:thicket-version` in `paper.jdn` and the Scaffold row in `README.md` record the scaffold version the paper was initialized from; they are not updated on later pulls.
Git history records each scaffold update the paper has taken.
Templates change only here; existing papers are not regenerated.
