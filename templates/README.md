# {{title}}
{{subtitle}}

| | |
|---|---|
| Slug | `{{slug}}` |
| Author | {{author}} |
| Kind | {{kind}} |
| Language | {{language}} |
| Status | see `paper.jdn` |
| Created | {{date}} |
| Scaffold | paper-thicket `{{thicket_version}}` |

## Layout

| Path | Contents |
|---|---|
| `TELOS.md` | Whose condition this {{kind}} should change, and why |
{{kind!=thesis}}| `paper.md` | The {{kind}}, one sentence per line. Its front matter holds the bibliographic metadata |
{{kind=thesis}}| `paper.md` | The thesis's own text: introduction and conclusion, one sentence per line. Its front matter holds the bibliographic metadata |
{{kind!=thesis}}| `ledger.md` | Decisions, with stable IDs (`D-001`) |
{{kind=thesis}}| `ledger.md` | The programme ledger: decisions, with stable IDs (`D-001`); a decision may adopt one from a chapter's repository |
| `sources-log.md` | Every source proposed, who proposed it, and what became of it |
| `references.bib` | Bibliography (BibTeX) of verified sources; cite as `[@key]` |
| `paper.jdn` | Workflow state: status, scaffold version, submission and publication records |
| `figures/` | Figures and their sources |
| `reviews/` | Reviews, one file each |
| `readings/` | Reading editions and handouts worth keeping |
| `private/` | Not in Git: chat exports, participant data |
| `build/` | Not in Git: generated output |
| `*.janet`, `templates/`, `extras/`, `skills/`, `THICKET.md`, `AGENTS.md` | Scaffold from paper-thicket; update with `git pull thicket main` |

{{kind=thesis}}## Chapters
{{kind=thesis}}
{{kind=thesis}}The chapters are paper repositories, each cited by name and tag.
{{kind=thesis}}
{{kind=thesis}}| Chapter | Repository | Tag |
{{kind=thesis}}|---|---|---|
{{kind=thesis}}
## Workflow

1. The author writes `paper.md` and decides. Only the author commits to `main`, or a tool acting on his explicit instruction under his identity, with `Drafted-by:` naming the tool (for example, the initialization commit made by `/new-paper`).
2. AI assistants work only on `edit/<yyyy-mm-dd>-<scope>` branches: language corrections (grammar, spelling and punctuation only) and drafts the author asked for, each commit marked with `Drafted-by:`. The author reviews and merges.
3. Reviews are files in `reviews/`. They never edit the {{kind}}.
4. Commits carry trailers: `Words:`, `Drafted-by:`, `Reviewed-by:`, `Refs:`.
5. Versions live in the front matter: `draft` and `date` in `paper.md`, and `version` in `slides.md` if there are slides. Frozen states are annotated tags; a release gets its own tag. Each tag is recorded in `ledger.md`.
6. A source enters `references.bib` only after the author has verified it; until then it stays `proposed` in `sources-log.md`. It is `accepted` only after the author has reread it for the claim it supports: memory of a source, the author's or an assistant's, is not a check.
7. Status values: `concept`, `draft`, `revision`, `ready-for-submission`, `submitted`, `accepted`, `published`, `withdrawn`. Record the status in `paper.jdn`, and change it only on an actual event or author decision.
