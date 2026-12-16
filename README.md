# F-singularities CAT

F-singularities CAT is a collaborative research website built with Jekyll 4, Markdown, and YAML. Mathematical exposition lives in PDFs. The static site uses locally hosted fonts, vector artwork, and plain JavaScript. Visitors need no account.

## Review the initial website

If you downloaded the release ZIP, extract the entire folder and double-click **`_preview/index.html`**. This is a portable snapshot of the built site. Its relative links and embedded search index work without a web server. Keep the folder intact. The top-level `index.html` is a Jekyll source template.

Open **_preview/projects/index.html** to view **F-regularity and finite generation of divisorial algebras**. See the [Projects guide](docs/PROJECTS.md) for uploading files and editing descriptions.

Open **`_preview/code/index.html`** for **Lean Proofs & Code**. Try searching for `iterateFrobenius_eq_pow` or filtering by **F-singularities and tight closure**. The three mathlib examples are external references. Their source and documentation links require an internet connection. Community projects can be added with the [code template](templates/records/code.md).

## Publish the first release

1. Follow [Deployment](docs/DEPLOYMENT.md) to create the GitHub repository, protect the main branch, and enable the GitHub Actions source for Pages. Include the hidden `.github` folder, `.ruby-version`, and `.gitignore`.
2. Set `editorial_email` and `repository_url` in [the site configuration](_config.yml) when you have public contact details. The site uses these values for contact and repository links.
3. Review the program names, descriptions, and [contribution guide](CONTRIBUTING.md). Confirm the editors and assign their GitHub permissions separately.
4. Merge through editorial review. The workflow checks the site and publishes only the built files. Configure your verified domain in Pages settings and rerun the workflow.

## Edit and preview

Use Ruby 3.3 and Bundler. Poppler enables optional full-text indexing of selected PDFs. On a Mac with Homebrew, `brew install poppler` provides the `pdftotext` command. The site still builds and searches page content without it.

```sh
gem install bundler -v 2.6.7
bundle install
bundle exec ruby scripts/validate.rb
bundle exec jekyll build
bundle exec ruby scripts/check_site.rb _site
bundle exec ruby scripts/preview.rb
bundle exec jekyll serve
```

Visit [the local site](http://127.0.0.1:4000/). The last two commands are independent. The preview script refreshes the offline snapshot after a root build. The server rebuilds pages during editing. Restart it after changing configuration or plugins.

## Where to work

| Goal | Starting point |
| --- | --- |
| Add a reference, proof, code project, problem, or profile | [Maintainer guide](docs/MAINTAINERS.md) and [record templates](templates/records/) |
| Submit a correction or a paper | [Contribution guide](CONTRIBUTING.md) |
| Upload project files or edit their descriptions | [Projects guide](docs/PROJECTS.md) |
| Typeset a document | [LaTeX instructions](templates/latex/README.md) and [version 1.0](templates/latex/v1.0/) |
| Edit the two research programs | [Program descriptions](_programs/) |
| Update the Frobenius and BCM illustrations | [Diagram sources and instructions](docs/art/README.md) |
| Adjust navigation, classifications, or series | [Structured data](_data/) |
| Edit site design | [Layouts](_layouts/), [includes](_includes/), and [styles](assets/css/main.css) |
| Deploy with a custom domain or recover a release | [GitHub Pages guide](docs/DEPLOYMENT.md) |

The generated directories `_site/` and `_preview/` are ignored by Git. Never edit them as the source of a change. Keep original records and PDFs under version control.

## Credits and rights

STIX Two Text and DM Sans are included under the SIL Open Font License. See the license files in [assets/fonts](assets/fonts/). The site uses original geometric line drawings as decoration. They do not assert properties of the research topics. Confirm distribution rights for each contribution. The initial repository does not impose a blanket license on contributed mathematics.
