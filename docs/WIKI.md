# Project Wiki

The directory at /wiki/ publishes reviewed Markdown pages from _records. Git stores their history. No separate GitHub Wiki, database, or public comment system is needed.

## Set up

Set editorial_email and repository_url in _config.yml before launching. Use a public inbox and the full HTTPS GitHub repository URL without a trailing slash. GitHub links assume the main branch. Require maintainer review for changes to main. Leave contacts blank for an offline preview. The preview can still generate a Markdown file.

## List a project

1. On Project Wiki, select **List a project**. Include a coordinator, a summary, and a concrete way to help. List only participants who consent to appearing publicly.
2. Select **Preview listing** and verify the contact route. The test button opens an email draft or visits the external form. No message is automatically sent.
3. Download the Markdown and attach it to an email to the editors. Alternatively, copy the Markdown, select **Create file on GitHub**, paste the text and propose a pull request. A GitHub account is needed for that route. Public pull requests are visible before review. Send private requests by email.
4. Editors can also copy [the project template](../templates/records/project.md). Replace all example values. Use one or both program slugs in topics. Use the authors list for coordinators and members for other participants.

## Review and publication

The proposed filename is provisional. Check active pull requests and existing pages, reserve the next unused FSCA-PJ number, and keep the published filename stable. For example, _records/FSCA-PJ-001.md builds at /id/FSCA-PJ-001/. Verify consent and the contact destination with the coordinator. Reject scripts, Liquid, embedded forms, and confidential details. Keep mathematical documents in the versioned PDF system described in [MAINTAINERS.md](MAINTAINERS.md).

Run the standard validation and build checks before merging. Verify the entry on the wiki, in search, and under the selected programs. Newest updates appear first. A project status describes collaboration availability only.

## Join and update

- **Open to collaborators** requires a public contact email or a public HTTPS join_url. The link takes precedence. A prospective participant uses **Join project** and the coordinator replies directly. There is no automatic enrollment.
- **Active** means work continues with the existing team. **Paused** and **Completed** keep the page accessible. These three states hide the join action.
- Once the coordinator confirms participation and obtains permission, edit members and updated via **Edit this page** or send the identifier and change to the editors. Use a quoted ISO calendar date. Editors review and merge. Never add private email correspondence to the repository.
- Record progress in dated Markdown sections. Use **Page history** to review earlier revisions. Removing a public name or address from a page does not erase Git history.
