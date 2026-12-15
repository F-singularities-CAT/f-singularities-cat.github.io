# Maintaining FSCA

## First release

Set the two public contact values in `_config.yml` when available. Enter an email address without a mailto prefix and the full HTTPS GitHub repository URL without a trailing slash or .git suffix. Both may remain empty while the initiative is being organized. No public data is generated from a maintainer’s private account.

Decide who can approve and publish changes. Rename the [CODEOWNERS example](../.github/CODEOWNERS.example) and replace its example with a real write-enabled editorial team. Protect the main branch and require review as described in [Deployment](DEPLOYMENT.md). A profile in the People directory confers no GitHub permissions.

## Add an entry

1. Read the submission, follow the primary source, check authorship, and confirm permission to display the material. Keep private correspondence outside the repository.
2. Reserve the next unused number in the appropriate series. Check open pull requests before assigning it. Copy the appropriate file in `templates/records/` to `_records/FSCA-XX-NNN.md`, using the real code and at least three digits. Preserve capitalization. No additional registry needs updating.
3. Replace every bracketed prompt. Quote YAML strings containing punctuation, dates, bibliographic data, and version numbers. Remove optional keys that have no value. Write short descriptive text in Markdown. Put formulas, proofs, and extended discussion in the PDF.
4. Add topic slugs and a status, then preview the generated page. Check its section, related research programs, search results, and direct links.
5. Submit a pull request. A coordinating editor checks the rendered change, evidence, attribution, permissions, and any PDFs before approval. Confirm the deployed page after merge.

### Series and locations

| Code | Section value | Markdown template | Purpose |
| --- | --- | --- | --- |
| LT | literature | literature.md | Published work, preprints, and announcements |
| LC | code | code.md | Lean proofs, ongoing formalizations, and research software |
| OP | problems | problem.md | Problems and conjectures |
| PE | people | person.md | Consenting participants |

The filename determines the permanent path. For example, a future `_records/FSCA-OP-001.md` would have the path `/id/FSCA-OP-001/` relative to the site base. Its first PDF version could be cited with the fragment `#v1.0`. Change titles, descriptions, and classification in place. Never reissue an identifier, rename a published file, or move a citation to a different path. For withdrawals, preserve a short explanatory page and consult the editor about any material that must be removed.

### Metadata

| Field | Use |
| --- | --- |
| `title`, `description` | Required plain text. The summary appears in lists and search. |
| `section`, `status` | Required. Match the series and a label in [statuses.yml](../_data/statuses.yml). |
| `topics` | Required list of program filenames without extension. Use an empty list for genuinely general items. |
| `keywords`, `authors` | Optional lists. Use full names in the confirmed order. |
| `citation`, `bibtex` | Optional strings. Use a YAML block for multiline BibTeX. The page offers copy and download controls. |
| `doi`, `arxiv` | Quoted identifiers without a URL prefix. Include a version suffix when relevant. |
| `links` | List of objects with `label` and public HTTPS `url`. Literature needs a DOI, arXiv ID, or public link. |
| `versions` | Optional list of PDF releases, newest first. |
| `index_pdf` | Optional boolean. Enable only with permission to publish extracted text in the search index. |

Copy the supplied templates for concrete YAML structure. The validator checks filenames, IDs, paths, references, topics, release dates, version ordering, and unfinished prompts. Markdown and Liquid are trusted site source. Review changes for unexpected HTML, scripts, or build directives before approving them.

## Maintain a document history

Create a folder per release, for example `documents/FSCA-OP-001/v1.0/` for an illustrative first problem. Use letters, digits, hyphens, dots, and underscores in filenames. Store the typeset PDF and any approved source bundle there. Paths in the data start with a single slash and exclude the GitHub project prefix.

Each version has a quoted dotted `version`, quoted ISO `released` date, `pdf` path, optional `source` path ending in .tex or .zip, and a brief `changes` description. To release a revision, add its files under a new directory and prepend the new version to the list. Keep older entries unchanged. A record with a PDF links to the newest release and every archived version.

The template releases use `templates/latex/v1.0/`. For a new release, create a sibling folder, rebuild the three PDFs and source ZIP, and update the template links in `contribute.html` and `problems.md`. Keep older template filenames intact. [The template guide](../templates/latex/README.md) covers pdfLaTeX and Overleaf. GitHub Actions does not compile submitted TeX.

### Submissions by category

- For papers, check the author list, version, DOI or arXiv number, and the primary source. Check any BibTeX entry against the displayed citation.
- For problems, keep the original wording in the first PDF. Record subsequent work in a revision and link to its source. Update the status to **Partial progress** or **Resolved** as appropriate. Retain the identifier.
- For people, put the full approved name in `title` and the role and affiliation in `description`. The directory sorts by title. Review periodically for stale roles and links.

## Lean proofs and research software

Copy [the code record](../templates/records/code.md) into `_records/FSCA-LC-NNN.md` with the next available number. Keep `section: code`. Credit the mathematical authors and the code contributors separately. Check the license before distributing files. Link to the result or problem that motivated the work and describe precisely what the code covers.

- Choose **Lean proof** for a completed formalization. Include qualified names in `declarations`. Compare the formal statement and hypotheses with the cited result, and check for unfinished steps and additional axioms.
- Choose **Lean work in progress** for an incomplete formalization. Identify the missing steps and any uses of `sorry`.
- Choose **Research code** for scripts, notebooks, or other software. List the inputs and expected output. Use `declarations: []` if no Lean declarations apply.

Use a public HTTPS repository for `project_url`. List at least one entry in `releases`, newest first. Include a quoted commit or release tag in `revision`, a quoted YYYY-MM-DD date in `released`, an HTTPS permalink to that revision in `url`, the exact `toolchain`, and reproduction instructions in `check`. Include `dependencies` such as the mathlib revision where relevant. Prepend later releases with a `changes` summary and retain earlier links. A companion PDF can have its own `versions` history.

The build validates metadata and displays instructions as text. It never runs submitted code or certifies a proof. Review instructions before trying them in an isolated environment. Confirm that the record appears on the relevant program pages and that you can find it by declaration or revision in search.

The separate [mathlib list](../_data/mathlib.yml) supplies external examples. Each entry needs a unique, stable `mathlib-` key, title, exact declaration, topic slugs, a source link pinned to the commit and line, and a documentation link to the named declaration. Open both links when reviewing an edit. These entries link directly to mathlib and do not receive FSCA identifiers.

## Programs and search

The homepage and Research Programs directory always display the two programs in order. Site search, the Lean Proofs & Code filters, and the submission form use the same files in `_programs/`. Keep the filenames stable and set each program’s `topics` to its own slug. Each program links to the other automatically.

| Order | Program | Topic slug |
| --- | --- | --- |
| 1 | F-singularities and tight closure | `f-singularities` |
| 2 | Mixed Characteristic Singularities | `mixed-characteristic` |

For a record spanning several programs, list every applicable slug in `topics`. A general entry can use `topics: []`. Add narrower subjects such as divisorial algebras to `keywords`. Related entries appear automatically on each selected program page.

A search matches all entered words across title, ID, authors, description, keywords, topics, metadata, and body text for programs and records. Section pages contribute titles, descriptions, and keywords. Search also includes the latest local PDF text when `index_pdf: true` and Poppler is available. Extracted text is public and can be imperfect for notation or scanned pages. Add descriptive keywords for concepts expressed only in symbols.

The client filters the generated JSON in the browser. Query and filter parameters make live search results shareable. No search service, tracking, or submissions database is required. The search file grows with the material you choose to index.

## Release checklist

Run these commands from the repository root after installing the bundle.

```sh
bundle exec ruby scripts/validate.rb
bundle exec jekyll build
bundle exec ruby scripts/check_site.rb _site
bundle exec ruby scripts/preview.rb
```

The first script checks source records and configuration. The second builds the site. The third checks the generated routes, internal links and fragments, and search coverage. The last regenerates the optional offline preview. A second build with `--baseurl /preview` and a matching checker argument tests project hosting.

Check the following manually before a release.

- Open the page on narrow and wide screens. Try keyboard navigation, slash to search, topic and classification filters, and Reset.
- Look up the permanent ID and check both the latest file and an older version if present. Verify the PDFs visually and inspect source archives for private files.
- Follow external links to confirm they still point to the intended sources. Automated checks stay local.
- Check the email draft and GitHub links. The site never sends messages or creates pull requests automatically.
- Resolve review comments and confirm the branch checks. Inspect the production URL after deployment.

See [Deployment](DEPLOYMENT.md) for domain changes, security settings, and recovery.

## Project Wiki

See [the project guide](WIKI.md) for status, consent, contact, and membership procedures. Reserve PJ identifiers for wiki pages.
