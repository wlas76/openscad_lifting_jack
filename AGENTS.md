# Project instructions

Use English for project files, identifiers, comments and commit messages.

## Scan references and construction geometry

Build a dimensioned schematic before designing mating parts. Use
`schematic_claw()` as the construction reference. Keep scan meshes in preview.
Derive mating surfaces and clearances from schematic dimensions and verify fit
against the reference and the unloaded physical claw.

## Commit keyword workflow

When the user requests a commit, inspect Git status, review staged and unstaged
changes, and run relevant checks. Present the proposed scope and exact English
commit message for confirmation. After confirmation, stage only reviewed files,
commit and push to the configured upstream. Ask for the destination if it is
missing or ambiguous. Never force-push. Verify the push and report its commit,
destination and remaining local changes. Seek renewed confirmation when the
reviewed changes or message change materially. Ordinary modeling changes do not
authorize a commit or push.
