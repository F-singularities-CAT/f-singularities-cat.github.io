# F-singularities CAT document templates

In the repository, the current files are in `v1.0/`. In the downloadable source ZIP, they are together in the main folder.

Choose `note.tex` for a theorem, technical note, lecture or short exposition, `survey.tex` for a longer introduction, or `problem.tex` for a problem or conjecture. Keep `fsca.sty` alongside the chosen file. Each file compiles independently and uses its own inline bibliography.

## Prepare a document

1. Copy the chosen file to a new name so you can refer back to the untouched template. Replace the bracketed fields, instructional paragraphs, citation and reference entry. Give the authors as a comma-separated list. Use a plain-text alternate title with `\texorpdfstring` for math in PDF bookmarks or metadata.
2. Uncomment `\FSCAtemplatefalse` in your copy to remove the template label. Edit the type, credit, classification, version and revision date. Use an editor-assigned identifier when available. An unassigned submission can say “ID pending” until release.
3. To include a link to the permanent record or the optional source archive, uncomment the respective `\FSCArecord` or `\FSCAsource` line and supply its full URL. Leave either line commented out to omit that link. Share source files only with permission.
4. Compile twice for references and inspect the resulting PDF. For a file named `manuscript.tex`, run

   ```sh
   pdflatex -halt-on-error manuscript.tex
   pdflatex -halt-on-error manuscript.tex
   ```

   A full TeX Live or MacTeX installation includes the required packages. On a smaller installation you will need AMS packages, PSNFSS with the Pazo and Helvetica fonts, geometry, microtype, xcolor, fancyhdr, titlesec and hyperref. In Overleaf, upload both files, choose the manuscript as the main document and select pdfLaTeX.
5. Before release, compare all metadata to the website record. Check that the PDF contains no remaining template prompts. Send the compiled PDF and optionally an archive containing all source dependencies, including `fsca.sty`. Keep private comments and auxiliary files out of that archive.

## Revisions and mathematical structure

Use `\revision{version}{date}{description}` with the newest entry first. On the next release, replace references to the previous version and date macros in the old history entry with their literal values. Keep the same permanent ID and retain earlier PDFs on the website.

The style defines section-based numbering for `theorem`, `proposition`, `corollary`, `lemma`, `conjecture`, `definition`, `example`, `question` and `remark`. Use `proof` for a complete argument or `proofsketch` for an outline. Longer documents can use the standard `\tableofcontents`. The body uses US Letter by default.
