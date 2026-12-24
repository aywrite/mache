#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2022-2026 Andrew Wright

# A build program to the contract in .github/workflows/README.md, called as
# `build_at.sh <commit> <binary>` and used by match.yml. There is no engine in
# this repository to build at a commit, so whatever it is asked for it builds
# the one in opponents.sh, and both sides of the match are the same engine.
set -euo pipefail

: "${1:?usage: build_at.sh <commit> <binary>}"
exec "$(dirname "$0")/opponents.sh" build stash v17.0 \
    "${2:?usage: build_at.sh <commit> <binary>}"
