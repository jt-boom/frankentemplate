# Frankentemplate

Blank-slate template for an LLM-maintained turbomachinery performance knowledge base. Fork or copy this repo to start a new wiki. Claude Code reads raw source documents and maintains a persistent, interlinked markdown knowledge base.

Based on Andrej Karpathy's [LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f) pattern.

## How it works

The repo has three layers:

- **`raw/`** — Your source documents. Drop files here. The agent reads them but never modifies them. Not tracked in git (kept local).
- **`wiki/`** — The knowledge base. Interlinked markdown pages maintained entirely by the agent. You read it; the agent writes it.
- **`CLAUDE.md`** — The schema. Tells Claude Code how the wiki is structured and what workflows to follow.

## Usage

### Add a source

1. Place the file in the appropriate `raw/` subdirectory (`papers/`, `textbooks/`, `data-sheets/`, `reports/`).
2. Tell Claude Code: **"ingest raw/papers/my-new-paper.md"**
3. The agent reads the source, writes a summary, creates or updates entity and concept pages, updates the index, and logs the operation.

### Ask a question

Just ask. The agent consults `wiki/index.md` to find relevant pages, reads them, and synthesizes an answer with citations. If the answer is worth keeping, ask the agent to file it as a new wiki page.

### Lint the wiki

Tell the agent: **"lint the wiki"**

It will check for orphan pages, dangling links, missing cross-references, contradictions, and gaps, then suggest fixes.

### Batch-ingest a large source

For a monolithic source too large for a single agent context, see `ingest-template.sh`. Copy it into the source's directory, list the chunk files, and run it — each chunk is ingested in a fresh Claude Code session.

## Directory structure

```
raw/
  papers/           # Academic papers, conference proceedings
  textbooks/        # Textbook chapters, reference material
  data-sheets/      # OEM specs, performance maps
  reports/          # Internal documents
  assets/           # Images, figures
wiki/
  index.md          # Master catalog of all wiki pages
  log.md            # Chronological record of operations
  overview.md       # High-level synthesis
  entities/         # Engines, components, materials
  concepts/         # Thermodynamics, aerodynamics, metrics
  sources/          # Per-source summaries
  comparisons/      # Cross-cutting analyses
```
