#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2022-2026 Andrew Wright

# Which openings this shard plays:
#
#     slice.sh <table> <book> <workdir> <pairs> <shards> <shard> <seed> [batch] [batches] [prior-pairs]
#
# The batch arguments default to 0 of 1, which is an unbatched run. A test that
# chains its batches passes them, because its batches share a seed and reserve
# the whole test between them rather than each reserving its own games.
#
# The last argument is for a batch that carries on a test from another run,
# whose seed was its own. An opening after the @ in it is where this batch
# starts, whatever the seed and the batch say.
#
# The book is counted rather than written down, so a book that changed size
# cannot move every shard but the first onto its neighbour's openings. The
# table is asked rather than grepped, because what an opening is depends on
# the format: a pgn holds a game per opening and an epd a position a line.
#
# Prints `key=value` lines for the caller: the file and the format fastchess
# is given, how many openings the file holds, the one this shard starts at and
# the one after the whole batch. Remarks from the slice go to stderr, one to a line.
set -euo pipefail

usage="usage: slice.sh <table> <book> <workdir> <pairs> <shards> <shard> <seed> [batch] [batches] [prior-pairs]"
table=${1:?$usage}
book=${2?$usage}
workdir=${3:?$usage}
pairs=${4:?$usage}
shards=${5:?$usage}
shard=${6?$usage}
seed=${7:?$usage}
batch=${8:-0}
batches=${9:-1}
prior=${10:-}
prior=${prior//[[:space:]]/}

book_file=$("$table" file "$book")
book_format=$("$table" format "$book")
openings=$("$table" count "$book" "${workdir}/${book_file}") \
    || { echo "slice.sh: no openings in the book" >&2; exit 1; }

slice=(python3 -m mache.book_slice --openings "$openings"
       --pairs "$pairs" --shards "$shards" --shard "$shard" --seed "$seed"
       --batch "$batch" --batches "$batches")
case "$prior" in
    *@*)
        IFS=, read -ra counts <<< "${prior%@*}"
        played=0
        for count in "${counts[@]}"; do
            played=$((played + 10#$count))
        done
        slice+=(--opening "${prior#*@}" --played "$played")
        ;;
    ?*)
        # chained batches share a seed and need no opening
        if [ "$batch" = "0" ]; then
            echo "prior_pairs names no opening to carry on from, so this run may play openings the earlier ones played" >&2
        fi
        ;;
esac

start=$("${slice[@]}")
# its remarks are the ones the call above made
next_opening=$("${slice[@]}" --next 2> /dev/null)

echo "book_file=${book_file}"
echo "book_format=${book_format}"
echo "openings=${openings}"
echo "start=${start}"
echo "next_opening=${next_opening}"
