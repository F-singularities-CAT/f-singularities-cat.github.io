# Contributing to FSCA

The coordinating editors review submissions before publication. Authors retain responsibility for their work. A listing records the status of the material and its source. Inclusion does not amount to peer review.

## Send an idea or correction

Use **Contribute** on the website to prepare a message. Copy or save the text and send it to the editorial address once it is listed. You can also paste the draft into a pull request. The form runs locally and makes no submission on its own.

Please include a short title, a relevant program, a description, and a verifiable source. For corrections, identify the record, PDF version, page, and proposed replacement. A submission may concern any of the following.

- **Literature.** Give the exact title and author order, citation, public version, DOI or arXiv link, and a sentence on relevance. Include checked BibTeX if available.
- **Lean proofs and code.** Use the [code template](templates/records/code.md). Credit the authors and contributors, cite the relevant mathematics, and link to the repository and exact revision. Give the toolchain, dependencies, and instructions for checking the proof or reproducing the computation. For Lean, name the declarations and disclose any gaps or extra assumptions.
- **Problems.** Credit the originator, state precise hypotheses and the question in a PDF, and document known cases or solutions with references.
- **Directory.** Share only information the person has approved for publication, including their role and preferred public link.

For any attached PDF, confirm permission to publish the file, index its text, and share optional LaTeX files separately. Link to the original when permission to redistribute files is unclear. Use email for private correspondence. Public GitHub history includes previous versions of files and pull requests.

## Propose a repository change

1. Fork the repository if needed. Create a branch from the current `main`.
2. For a new item, coordinate a permanent ID with an editor and copy the relevant [Markdown template](templates/records/) into `_records/`. To revise an item, edit the existing record. Follow the [maintainer guide](docs/MAINTAINERS.md).
3. Preserve the old releases. For documents, put the compiled PDF and any permitted source archive in a new version directory. Remove auxiliary files, private comments, and credentials. For code, add the new revision at the top of the release list.
4. Run the checks in [README](README.md) and inspect the rendered page. If you cannot build locally, say so in the pull request. GitHub Actions also checks submissions.
5. Open a pull request targeting `main`. Fill in the checklist and request editorial review. An editor confirms the ID, classification, and permissions before merging.

For a draft that has no ID yet, use the email route or ask an editor to reserve one before adding a record. You can contribute a correction by editing an existing record without reserving an ID.

## Projects

Use the [Project Wiki guide](docs/WIKI.md) to propose a listing, join a team, or update a page.
