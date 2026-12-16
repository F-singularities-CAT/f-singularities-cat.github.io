# Project Wiki

The [wiki source](../wiki.md) contains the Contributors, Videos, and Human writeups sections for **F-regularity and finite generation of divisorial algebras**. Edit that Markdown file to update those sections.

## Publish an AI writeup or Lean verification

1. Open the [project’s upload folder](../documents/f-regularity-and-divisorial-algebras/ai/) on GitHub. Choose **Add file → Upload files**, or copy the files directly into that folder in your local checkout. Add PDFs and archives such as ZIP or TAR.GZ directly to the folder.
2. To add a description next to a file, edit [the descriptions file](../_data/divisorial_algebra_files.yml). Use the exact filename as the key. For the first entry, replace the empty mapping (`{}`) with a line like this:

   ```yaml
   "lean-verification.zip": "Lean source and verification output for the project."
   ```

   Add or edit one line per file. A file with no description still appears as a link.
3. Commit the changes together and open a pull request. Once the changes merge to `main` and GitHub Pages deploys the build, the file links and descriptions appear under **AI writeups and Lean verifications**.
