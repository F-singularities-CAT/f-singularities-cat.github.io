# Research program illustrations

The first two illustrations are typeset from [programs.tex](programs.tex) with TikZ and pdfLaTeX. The website uses the resulting SVGs directly, so a Pages build needs no TeX installation. The glyphs are outlines and do not depend on the reader’s fonts.

The first picture gives the Frobenius endomorphism in characteristic *p*. The second uses *B* for a perfectoid big Cohen–Macaulay algebra over the absolute integral closure of *R*. Its lower line is the test ideal of a pair relative to that algebra. See [Ma and Schwede, Section 6](https://arxiv.org/abs/1806.09567) for notation and hypotheses.

To refresh the two files, run these commands from this directory with TeX Live and Poppler installed.

```sh
pdflatex -halt-on-error programs.tex
pdftocairo -svg -f 1 -l 1 programs.pdf ../../assets/art/frobenius.svg
pdftocairo -svg -f 2 -l 2 programs.pdf ../../assets/art/bcm.svg
```

The PDF is a local intermediate file. Commit the TeX source and both SVGs. Keep the `art` and `art_alt` fields in the two corresponding program files in sync with the images.
