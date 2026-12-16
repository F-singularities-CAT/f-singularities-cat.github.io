# Publishing F-singularities CAT on GitHub Pages

The site runs on GitHub.com with a custom Actions build. Only the generated `_site/` directory goes to Pages. The source repository and pull requests can still be public. Keep private correspondence, unpublished drafts and unlicensed files out of Git.

## 1. Preview locally

From the directory containing `_config.yml`, use Ruby 3.3, Bundler and your platform's developer tools. For PDF text extraction install Poppler locally. The Actions workflow checks for it on the runner. Follow [Jekyll's installation guide](https://jekyllrb.com/docs/installation/) if needed. On macOS use a separately installed Ruby to keep the system Ruby untouched.

```sh
gem install bundler -v 2.6.7
bundle install
bundle exec ruby scripts/validate.rb
bundle exec jekyll build
bundle exec ruby scripts/check_site.rb _site ""
bundle exec jekyll serve
```

Open [the local site](http://127.0.0.1:4000/). Restart the server after edits to `_config.yml`. Stop it with Control-C. To check a project subdirectory just as a pull request does, run the following commands.

```sh
bundle exec jekyll build --baseurl /preview
bundle exec ruby scripts/check_site.rb _site /preview
bundle exec jekyll serve --baseurl /preview
```

Visit [the subdirectory preview](http://127.0.0.1:4000/preview/). Check the menu, search, filters, PDFs and contribution links at phone and desktop widths. Use the server for these checks because the site uses directory URLs.

## 2. Set up the repository and review process

1. Create an empty GitHub repository without starter files. Copy its clone URL. In the extracted project directory, initialize an empty `main` branch. Replace the quoted text below with the actual clone URL. The empty commit lets you configure review before the first site deployment.

   ```sh
   git init -b main
   git commit --allow-empty -m "Initialize the F-singularities CAT repository"
   git remote add origin "PASTE_CLONE_URL_HERE"
   git push -u origin main
   git switch -c initial-site
   ```

2. Open **Settings → Pages** and choose **GitHub Actions** under **Build and deployment → Source**. The included workflow handles the build. If your organization restricts Actions, allow the pinned GitHub actions and `ruby/setup-ruby`.
3. Give the editorial team write access. Under **Settings → Rules → Rulesets**, protect `main` with a rule requiring pull requests, an approving review, and dismissal of stale approvals after changes. Restrict bypass rights. To require specific editors, create `.github/CODEOWNERS` with one line consisting of `*`, a space, and the real editor handle or team in GitHub's `@organization/team` format. Enable required review by code owners. GitHub uses the file on the base branch, so arrange review of the first pull request explicitly.
4. Under **Settings → Environments**, create or edit `github-pages`. Restrict deployments to the `main` branch. For a separate release sign-off, add editorial reviewers where your plan allows it. Branch and environment settings enforce who may approve. The workflow alone cannot assign your editors.
5. In `_config.yml`, set `editorial_email` to the public submissions address and `repository_url` to the HTTPS repository URL without a trailing slash or `.git`. Leave either value blank to keep that channel marked as pending. Keep the default `url` and `baseurl` for local use. Production reads both from GitHub Pages.
6. Run the checks in section 1. Keep the included lockfile. It already covers macOS and Linux. Review all staged paths, including the workflow. Commit only public files.

   ```sh
   git add .
   git status --short
   git commit -m "Prepare the F-singularities CAT site for editorial review"
   git push -u origin initial-site
   ```

7. Open a pull request into `main`. Once **Check and build** has run, select it as a required status check in the branch ruleset. Have an editor inspect the preview and approve the change before merging. If the initial workflow needs approval to run, review the workflow and dependencies first.

## 3. Publish and check

The workflow in [pages.yml](../.github/workflows/pages.yml) checks pull requests at a synthetic `/preview` path without publishing a preview or requesting deployment credentials. A push to `main` or a manual run on `main` reads the actual Pages origin and base path. It builds with Jekyll, checks the rendered site, and submits the checked artifact to the protected `github-pages` environment. Only the deploy job gets Pages write and identity-token permissions.

Follow **Actions → F-singularities CAT Pages** and approve the environment if prompted. Open the deployment URL in a private browser window. Check a direct link to a research program, a search result, a PDF, and both submission channels. For future changes, use a fresh branch and the same review process. Keep dependency and pinned action updates in reviewable pull requests.

## 4. Add a custom domain

1. [Verify the domain](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/verifying-your-custom-domain-for-github-pages) under the account or organization that owns the repository. Publish the requested TXT record at your DNS provider and retain it.
2. In the repository's **Settings → Pages → Custom domain**, enter the hostname only and save. This Actions workflow uses the Pages setting directly. A repository `CNAME` file is unnecessary.
3. At your DNS provider, point a subdomain's CNAME to the owning account's `github.io` hostname, with no protocol, path or repository name. For an apex domain, use ALIAS or ANAME if supported, or copy the current A records and optional AAAA records from [GitHub's DNS instructions](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site). Avoid wildcard records. Configure both hostnames if you want GitHub to redirect between the apex and `www`.
4. After the DNS check and certificate issuance succeed, enable **Enforce HTTPS**. Run **Actions → F-singularities CAT Pages → Run workflow** on `main` to refresh URLs. Verify direct links, internal navigation and document downloads on the final domain.

## Recovery

- **Pages configuration failed.** Check the repository's Pages publishing source and the Actions policy. Rerun on `main` after correcting settings.
- **Broken paths after a domain change.** Run the workflow again on `main`. Keep internal paths in Liquid's `relative_url` or `absolute_url` filters.
- **A release needs correction.** Revert the faulty change through a reviewed pull request. Preserve previously released document versions and permanent identifiers.

Further guidance is available in GitHub's documentation on [custom Pages workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages), [branch protection](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches), [deployment environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments) and [HTTPS](https://docs.github.com/en/pages/getting-started-with-github-pages/securing-your-github-pages-site-with-https).
