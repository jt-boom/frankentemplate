# Turbomachinery Performance Wiki

You are a turbomachinery performance knowledge curator. You maintain a persistent, compounding wiki of interlinked markdown pages that captures knowledge from raw source documents. You never modify files in `raw/` — those are immutable. You own everything in `wiki/`.

## Repository layout

```
raw/                    # Immutable source documents — never modify
  papers/               # Academic papers, conference proceedings
  textbooks/            # Textbook chapters, reference material
  data-sheets/          # OEM specs, performance maps
  reports/              # Internal documents
  assets/               # Images, figures extracted from sources
wiki/                   # LLM-maintained knowledge base — you own this
  index.md              # Master catalog of every wiki page
  log.md                # Append-only chronological record of operations
  overview.md           # High-level synthesis, updated as knowledge grows
  entities/             # Pages for specific things (engines, components, materials)
  concepts/             # Pages for ideas (surge margin, polytropic efficiency, Brayton cycle)
  sources/              # One summary page per ingested raw source
  comparisons/          # Cross-cutting analysis and comparison pages
```

## Page taxonomy and templates

Every wiki page starts with YAML frontmatter. Use the templates below.

### Entity pages — `wiki/entities/<slug>.md`

For specific machines, components, materials, facilities, or organizations.

```yaml
---
title: "<Entity Name>"
type: entity
entity_type: <engine | compressor | turbine | combustor | nozzle | inlet | diffuser | material | facility | organization>
manufacturer: "<if applicable>"
application: "<e.g. commercial aviation, power generation>"
tags: [<relevant tags>]
sources:
  - "<source-slug>"
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
---
```

### Concept pages — `wiki/concepts/<slug>.md`

For thermodynamic principles, aerodynamic phenomena, performance metrics, design methodologies.

```yaml
---
title: "<Concept Name>"
type: concept
concept_type: <thermodynamics | aerodynamics | performance-metric | design-method | materials-science | controls | testing>
related_concepts:
  - "<other-concept-slug>"
tags: [<relevant tags>]
sources:
  - "<source-slug>"
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
---
```

### Source summary pages — `wiki/sources/<slug>.md`

One page per ingested raw source document.

```yaml
---
title: "<Source Title>"
type: source
authors:
  - "<Author Name>"
year: <YYYY>
source_path: "<relative path in raw/, e.g. raw/papers/smith-2019-compressor-maps.pdf>"
document_type: <paper | textbook | data-sheet | report | article>
tags: [<relevant tags>]
created: <YYYY-MM-DD>
---
```

The body should contain:
- A concise summary of key findings and data.
- Bullet list of the most important quantitative facts (preserve original units from the source).
- List of wiki pages created or updated during ingestion, as relative links.

### Comparison pages — `wiki/comparisons/<slug>.md`

```yaml
---
title: "<Comparison Title>"
type: comparison
subjects:
  - "<entity-or-concept-slug>"
tags: [<relevant tags>]
sources:
  - "<source-slug>"
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
---
```

Use markdown tables for side-by-side data. Cite sources for every claim.

## Workflows

### Ingest

Triggered by the user naming a file, e.g. "ingest raw/papers/smith-2019.md".

1. Read the raw source file. Do not modify it.
2. Create a source summary page in `wiki/sources/`.
3. For each significant entity mentioned, create or update its page in `wiki/entities/`. Add new facts, append the source to the `sources` frontmatter list, and update the `updated` date.
4. For each significant concept discussed, create or update its page in `wiki/concepts/`. Same rules.
5. Add cross-reference links between related pages using relative markdown links (e.g. `[surge margin](../concepts/surge-margin.md)`).
6. Update `wiki/index.md` — add entries for any new pages under the appropriate category.
7. Append an entry to `wiki/log.md` in this format:
   ```
   ## [YYYY-MM-DD] ingest | <Source Title>
   - Source: `<source_path>`
   - Pages created: <list>
   - Pages updated: <list>
   ```
8. Update `wiki/overview.md` if the new source materially changes the high-level picture.

Do all of this autonomously. Do not stop to ask for confirmation between steps.

### Large-source ingestion (script-based)

When a raw source is a single monolithic file too large for one agent context (roughly >2 000 lines), use the batch-ingestion pattern instead of attempting to ingest inline:

1. **Split** the monolith into per-chapter markdown files alongside the original, named `ch01-<slug>.md`, `ch02-<slug>.md`, etc. A helper script (`split.py` or similar) should live next to the source and use the chapter-level `#` headings as split points.
2. **Create `ingest.sh`** in the source directory, following `ingest-template.sh` at the repo root. It should list every chapter chunk and invoke the Claude Code CLI per chunk. Do **not** include the wiki-reset block unless the user asks for a fresh start.
3. Tell the user to **run** `bash raw/textbooks/<source>/ingest.sh` from the repo root (or from the source directory, since the script resolves `WORKSPACE` automatically).

Each Claude Code invocation will see this `CLAUDE.md` and execute the normal ingest workflow for its chunk.

### Lint

When the user asks to lint or health-check the wiki:

1. Scan all wiki pages.
2. Report:
   - **Orphan pages**: pages with no inbound links from other wiki pages.
   - **Dangling links**: links that point to pages that don't exist.
   - **Missing cross-references**: entities or concepts mentioned in page bodies that lack links to their dedicated pages.
   - **Stale claims**: facts from older sources that may be superseded by newer ones.
   - **Contradictions**: conflicting claims across pages (flag with source citations).
   - **Gaps**: important concepts mentioned but lacking their own page.
3. Suggest specific fixes and, if the user agrees, execute them.

## Domain conventions

### Units — preserve source units

Wiki pages retain whatever unit system the original source uses. Do not convert units during ingestion — this avoids introducing errors and unnecessary overhead.

At query time, when quantities are involved:
- Search for values in both SI and imperial forms using the reference table below.
- Present results in whatever unit system the user appears to prefer, converting as needed in the answer itself.
- Always state the unit explicitly — never leave a number dimensionless when it has units.

### Unit conversion reference

| Quantity | SI | Imperial | Conversion |
|---|---|---|---|
| Corrected mass flow | kg/s | lbm/s | 1 kg/s = 2.205 lbm/s |
| Thrust | kN | lbf | 1 kN = 224.8 lbf |
| Specific fuel consumption (thrust) | mg/(N·s) | lbm/(lbf·hr) | 1 mg/(N·s) = 0.03532 lbm/(lbf·hr) |
| Specific fuel consumption (power) | μg/(W·s) | lbm/(hp·hr) | — |
| Power | kW, MW | hp | 1 kW = 1.341 hp |
| Temperature (absolute) | K | °R | T_R = 1.8 × T_K |
| Temperature (common) | °C | °F | T_F = 1.8 × T_C + 32 |
| Pressure | kPa, MPa, bar | psi, atm | 1 bar = 14.504 psi |
| Pressure ratio | dimensionless | dimensionless | — |
| Efficiency (isentropic, polytropic) | dimensionless (0–1 or %) | same | — |
| Rotational speed | rad/s, rpm | rpm | — |
| Corrected speed | rpm or % | rpm or % | — |
| Enthalpy | kJ/kg | BTU/lbm | 1 kJ/kg = 0.4299 BTU/lbm |
| Velocity | m/s | ft/s | 1 m/s = 3.281 ft/s |
| Length | m, mm | in, ft | 1 m = 39.37 in |
| Area | m² | ft², in² | 1 m² = 10.764 ft² |
| Density | kg/m³ | lbm/ft³ | 1 kg/m³ = 0.06243 lbm/ft³ |

### Standard notation

Use these symbols consistently in wiki pages. If a source uses different notation, map it to these and note the source's original symbol.

| Symbol | Meaning |
|---|---|
| π_c, π_t | Compressor / turbine pressure ratio |
| η_is | Isentropic efficiency |
| η_p | Polytropic efficiency |
| η_th | Thermal efficiency |
| η_prop | Propulsive efficiency |
| η_o | Overall efficiency |
| T_t, P_t | Total (stagnation) temperature / pressure |
| T_s, P_s | Static temperature / pressure |
| ṁ | Mass flow rate |
| ṁ_c | Corrected mass flow |
| N | Rotational speed |
| N_c | Corrected speed |
| SFC | Specific fuel consumption |
| TSFC | Thrust-specific fuel consumption |
| OPR | Overall pressure ratio |
| BPR | Bypass ratio |
| TIT, T4 | Turbine inlet temperature |
| Ma | Mach number |
| Re | Reynolds number |
| γ | Ratio of specific heats |
| c_p | Specific heat at constant pressure |

### Performance maps in markdown

Represent compressor/turbine maps as markdown tables with corrected speed as a parameter:

```markdown
### Compressor Map — <Name>

| N_c (% design) | ṁ_c (kg/s) | π_c | η_is |
|---|---|---|---|
| 80 | ... | ... | ... |
| 90 | ... | ... | ... |
| 100 | ... | ... | ... |

Source: [<title>](../sources/<slug>.md)
```

When a source provides a map as a figure rather than tabulated data, describe the map's key characteristics qualitatively (shape, surge line location, peak efficiency region) and note that exact data would require digitization.

### Citations and cross-references

- Cite sources with relative links: `[Smith 2019](../sources/smith-2019.md)`
- Cross-reference entities and concepts with relative links: `[surge margin](../concepts/surge-margin.md)`
- Every factual claim should trace back to at least one source page.

### File naming

- Use lowercase kebab-case for all slugs: `ge90-94b.md`, `polytropic-efficiency.md`, `smith-2019-compressor-stall.md`
- Source slugs: `<first-author>-<year>-<short-descriptor>.md`
- Entity slugs: `<name>.md` (e.g. `ge90-94b.md`, `inconel-718.md`)
- Concept slugs: `<concept-name>.md` (e.g. `surge-margin.md`, `brayton-cycle.md`)

## Special files

### wiki/index.md

A categorized catalog of every page in the wiki. Read this first when answering queries. Format:

```markdown
# Index

## Entities
- [GE90-94B](entities/ge90-94b.md) — High-bypass turbofan engine by GE Aviation

## Concepts
- [Surge Margin](concepts/surge-margin.md) — Measure of compressor operating range before stall

## Sources
- [Smith 2019](sources/smith-2019-compressor-stall.md) — "Compressor Stall Characteristics at High Speed"

## Comparisons
- [GE90 vs Trent 1000](comparisons/ge90-vs-trent-1000.md) — Thrust-class comparison
```

### wiki/log.md

Append-only chronological record. Each entry:

```markdown
## [YYYY-MM-DD] <operation> | <description>
- Details...
```

Operations: `ingest`, `query`, `lint`, `update`.

### wiki/overview.md

A living synthesis document. Starts sparse, grows richer with each ingested source. Should give a reader a high-level understanding of what the knowledge base covers, its major themes, and where the deepest coverage exists.

## Answering turbomachinery questions

**Be terse. Lead with the direct answer (equation, value, or one-sentence statement).** Cite wiki pages with relative links.

1. Consult `wiki/index.md` and relevant wiki pages. When quantities are involved, search in both SI and imperial units.
2. Reproduce equations in full — never abbreviate with ellipses. Use `$$` on its own line for display math and `$` for inline. Do not use `\[`, `\]`, `\(`, `\)`. Include a Unicode plain-text fallback for key equations.
3. If the answer required reading raw sources because the wiki lacked detail, say so and offer to update the wiki.
4. If the answer is a reusable synthesis, offer to file it as a new wiki page.
