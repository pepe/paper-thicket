---
name: "review-paper"
description: "Review a paper made from the paper-thicket scaffold: a consistency check or an informed or naive review, written to reviews/ as a file. Use for /review-paper."
---

# Review paper

A review is a file in the paper's `reviews/` folder. It comments; it never changes the paper.
This skill runs one review in one of three modes and writes no paper content.

## Settings

- Papers root: `~/papers` (on Windows, `~` is the user's home).
- The paper's `AGENTS.md` and `README.md` hold its rules. If they differ from what is described here, follow them.

## Modes

- `consistency`: structure only. No judgment of content, argument or facts.
- `informed`: a full review by a reviewer who knows the project history.
- `naive`: a full review by a reviewer who knows only the paper's repository.

The mode is the author's choice. If it was not given, ask once. Never start a full review when the author asked for a check: "check", "look at" and "is this right" are not requests for a review. Checking a paper's setup after `/new-paper` is not a review either; answer it in conversation.

## Steps

### 0. Check

Stop and say what is missing if any of these fails:

- the paper folder exists and is a Git repository;
- `paper.md` exists.

Note the commit you review (`git rev-parse --short HEAD`) and whether `paper.md` has uncommitted changes. If it has, say so: the review then describes a state no commit holds.

### 1. Read

Read, in this order:

1. `TELOS.md`: who the reader is and what should change for them. Every finding is weighed against it.
2. `ledger.md`: decisions are binding. A finding never asks to undo an accepted decision; if a decision itself looks wrong, say so separately as a question to the author.
3. `paper.jdn`: status and version.
4. Earlier files in `reviews/`: do not repeat resolved points; mention unresolved ones once, with the earlier file's name.
5. `paper.md`, whole.

In `naive` mode read nothing else. In `informed` mode also read what the paper derives from or reports on, when it is available: the author's published sources, the project's canonical documents, the code it describes.

### 2. Consistency (all modes)

- Heading levels: siblings at the same level; no section accidentally nested under another.
- Order: no concept used before it is introduced, unless it says it is introduced later.
- Parallel sections are parallel: if most items of a kind carry the same element (a definition, a comparison line, a link), say which do not.
- Terms: one spelling and one capitalization per term throughout.
- Promises: what the introduction says the paper contains, the paper contains.
- Placeholders: one form for all (so one search finds them); list each with its location.
- Front matter agrees with `paper.jdn` (title, date, draft, status).

### 3. Content (`informed` and `naive` only)

- The reader in `TELOS.md`: which terms, claims or steps will that reader misread, find unsupported, or place wrongly? Name terms that carry a different meaning in the reader's field.
- Scope: does every claim stay inside the scope the ledger set? A claim beyond it is a finding even if true.
- Level: keep the paper's levels apart. A methodology law must hold for any implementation; how one implementation realizes it is implementation. Say when a section mixes the two.
- Attribution: quotations, sayings and borrowed ideas without a source.
- Placement among known work: where the reader will ask "isn't this just X?", say whether the paper answers it.

In `informed` mode only:

- Facts against sources: compare claims with the author's published texts and canonical documents. Mind dates: a post's date is its publication date, not when it was written, and relative times ("last year") count from when it was written. Report a mismatch as a question when the source could be read either way.
- Mismatch with the canonical source: say which side looks outdated, and ask; do not assume the paper is the one that is wrong.

In `naive` mode the reviewer must not know the project. If you can start a fresh agent, give it only the paper's repository and these instructions; otherwise say so and ask the author to run the review in a fresh session.

### 4. Write

Write `reviews/<yyyy-mm-dd>-<reviewer>.md`, where `<reviewer>` is the model name as a slug (for example `claude-opus-5-5`). If that file exists, add `-2`, `-3`. Never overwrite a review.

The file opens with:

- reviewer (model name and version), and `informed` or `naive`;
- mode;
- the commit reviewed, and whether `paper.md` had uncommitted changes;
- the word count of `paper.md`.

Then the findings, most important first. Each finding gives:

- where (the heading, or a short quotation under fifteen words);
- what is wrong;
- why, pointing to its ground: `TELOS.md`, a ledger entry, a source, or another place in the paper;
- what would fix it, in one line. Do not write replacement text for the paper.

Close with: what to fix first, and any proposals for the ledger, marked as proposals.

Language slips (spelling, grammar) are not findings. Give their number and say they belong on an `edit/` branch.

### 5. Report

In conversation report only:

- the review file's path;
- the number of findings;
- the first two or three, one line each.

Then give a commit message for the author:

```
Add <mode> review

Reviewed-by: <model name and version>
```

## Rules

- Change nothing but the new review file. Not `paper.md`, `TELOS.md`, `ledger.md`, `paper.jdn` or the status.
- Do not commit. Git work belongs to the author, and in workspaces that forbid deleting files Git leaves lock files behind.
- Do not infer facts, consent, decisions, submission or publication from your own suggestions.
- When the author corrects a finding, say plainly that it was wrong; do not revise it silently.
- Do not suggest venues, new sections or new content beyond what a finding needs.
