# Projects

Edit the [project page source](../projects.md) to update the project description, videos, and human writeups for **F-regularity and finite generation of divisorial algebras**. Edit the [contributor list](../_data/contributors.yml) to update the names and links that appear on both Projects and People. Both pages sort the list by last name.

## Publish an AI writeup or Lean verification

1. Open the appropriate upload folder on GitHub or in your local checkout.

   | Page section | Upload folder |
   | --- | --- |
   | Lean verifications | [lean](../documents/f-regularity-and-divisorial-algebras/lean/) |
   | AI writeups | [ai](../documents/f-regularity-and-divisorial-algebras/ai/) |
   | AI writeups on related questions | [related-questions](../documents/f-regularity-and-divisorial-algebras/related-questions/) |

   Add PDFs and archives such as ZIP or TAR.GZ directly to the folder. On GitHub, choose **Add file → Upload files**.
2. To add a description, edit [the descriptions file](../_data/divisorial_algebra_files.yml). Under the matching folder name, add an indented entry keyed by the exact filename. If the folder has `{}` next to it, remove the braces before adding the first entry.

   ```yaml
   related-questions:
     "related-question.pdf": "An AI writeup on a question that grew out of the project. See the [related paper](https://example.org/paper)."
   ```

   Use `[link text](https://example.org)` for a clickable link in a description. Files with no description still appear as links.
3. Commit the changes together and open a pull request. Once the changes merge to `main` and GitHub Pages deploys the build, the file links and descriptions appear in the corresponding section on Projects.
