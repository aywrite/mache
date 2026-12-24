# Working on mache

The tools are short enough to read. This file is for what reading them will not
tell you.

## The tests and the lints

```
python3 -m pip install -e '.[test]'
python3 -m pytest tests
pre-commit run --all-files
```

The quotes are for the shell, which would otherwise read the brackets as a
pattern to match files with. The package needs nothing outside the standard
library, so the install is for the tests and for the command names.

`pre-commit` runs ruff, shellcheck, check-yaml, check-toml and the whitespace
hooks. Both the tests and the lints are gated in ci, on Python 3.10 and 3.12.
The 3.10 leg is what holds the floor `requires-python` declares.

The command line is what a caller runs, so the tests run it rather than calling
`main` themselves: `python3 -m mache.<tool>` with the repository root on
`PYTHONPATH`, which is what the composite action arranges for a job.

## Commits

Conventional commits with a scope from `package`, `action`, `ci`, `docs`,
`deps`. A hook checks it, so a guess at a scope is rejected rather than quietly
accepted. Pull requests are reviewed before they merge.

## Releasing

The version lives in `mache/__init__.py` and nowhere else. Run the Prepare
release workflow from the actions tab and pick a level of patch, minor or
major. It bumps the version, prepends the changelog section for it and opens a
pull request with those two files. That branch is red until one more commit is
on it: the reusable workflows pin the actions beside them, those pins have to
name the version being released, and `GITHUB_TOKEN` may not write under
`.github/workflows/`, so the workflow cannot move them itself.
`.github/workflows/README.md` says what the pins are.
The calls shown in `examples/`, `docs/QUICKSTART.md`,
`.github/workflows/README.md` and the README's call of the root action name the
same version and move in the same commit. `tests/test_examples.py` holds them to
it.
Merging that pull request tags `vX.Y.Z` on
the commit that carries the version and starts the release, which refuses a tag
that does not match `__version__`, builds the sdist and the wheel, plays a
small match through `strength.yml` at the new tag, publishes them and makes the
GitHub release from the tag's message. `match.yml` is that match, and it also
runs on pull requests, except on the release branch, whose pins name a tag that
is not cut yet. A release whose match fails has a tag and nothing published. Closing the pull
request without merging calls the release off, since nothing is tagged or
published until it lands.

The release commit is `chore(package): prepare for <version>`. The commit-msg
hook does not run on a runner, so that scope is chosen by the workflow rather
than checked by anything. `git-cliff --unreleased` prints what the next section
would say.

There is no moving `v0` tag. A consumer pins the commit a release is tagged at,
and a tag that moved would leave two releases answering to one name.

The `--json` shape is a contract from `0.1.0` on. `JSON_FORMAT` says which
shape, fields are added and not removed, and a change that cannot be made that
way raises the number.

## The action at the root and the site

`action.yml` at the root is the one GitHub Marketplace lists. It runs the
package from its own checkout, so it has no pin to move. Whether a release is
listed is set on the GitHub release itself, by its Marketplace checkbox.

`docs/` is the site GitHub Pages builds, with Jekyll and the theme named in
`docs/_config.yml`. Each page's address and place in the menu are set there
rather than in front matter, which GitHub would show as a table when the file
is read in the repository. A link out of `docs/` is written as a full URL,
since the site has nothing above it. `tests/test_docs.py` checks both.

## What stays out of this repository

Planning documents, unless one has been asked for. Keep them in a scratch
directory.

Some of the planning for this work is kept privately, outside this repository.
Its name, its URL and its path stay out of everything committed here: commit
messages, pull request bodies, code comments, documentation and workflow
comments. `AGENTS.local.md` is gitignored, so a pointer to it can exist on one
machine and never in the tree.

## Writing

Anything a reader sees (commit messages, pull request bodies, documentation,
comments) is written plainly. Short declarative sentences. Parentheses rather
than em dashes. Say what changed and why.

Some things read as generated and are avoided: three-part parallel
constructions, hype words (robust, comprehensive, powerful, seamless), clever
closing lines, and the same idiom twice in one file.
