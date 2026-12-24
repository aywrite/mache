# SPDX-License-Identifier: MIT
# Copyright (C) 2022-2026 Andrew Wright

"""Every action has a readme, and its tables name what the action takes.

The top readme sends a reader to the one beside each action. An input that is
only in action.yml is one that reader does not find, and one that is only in
the readme is a line in a workflow that does nothing.
"""

import re

import pytest
from test_reusable import ROOT, read_surface

ACTIONS = sorted(path.parent for path in (ROOT / "actions").glob("*/action.yml"))


def listed(readme, heading):
    """The first column of the table under a heading."""
    section = re.search(
        rf"^## {heading}\n(.*?)(?=^## |\Z)", readme, re.MULTILINE | re.DOTALL
    )
    assert section, f"no {heading} section"
    return set(re.findall(r"^\| `([a-z0-9_]+)` \|", section.group(1), re.MULTILINE))


@pytest.mark.parametrize("action", ACTIONS, ids=lambda path: path.name)
def test_the_readme_lists_what_the_action_declares(action):
    readme = (action / "README.md").read_text(encoding="utf-8")
    lines = (action / "action.yml").read_text(encoding="utf-8").splitlines()
    inputs, outputs = read_surface(lines)
    assert inputs and outputs
    assert listed(readme, "Inputs") == inputs
    assert listed(readme, "Outputs") == outputs
