# `actions/play-shard`

Works out which openings a shard plays, and plays them with fastchess. The
engines have to be built and in `workdir` first, where `actions/setup` leaves
fastchess and the books.

```yaml
- uses: aywrite/mache/actions/play-shard@<sha> # v0.8.0
  with:
    candidate: new
    candidate_binary: ./new
    opponent: old
    opponent_binary: ./old
    book: 8moves_v3
    pairs: ${{ needs.plan.outputs.pairs }}
    shards: ${{ needs.plan.outputs.count }}
    shard: ${{ matrix.shard }}
    seed: ${{ github.run_id }}
    time_control: 10+0.1
    max_match_minutes: 150
```

## Inputs

| input | default | what it is |
| --- | --- | --- |
| `candidate` | required | what one side is called in the games |
| `candidate_binary` | required | its binary, relative to `workdir` |
| `opponent` | required | what the other side is called, which has to be a different name |
| `opponent_binary` | required | its binary, relative to `workdir` |
| `book` | required | the book name |
| `book_table` | empty | the book table, as `actions/setup/README.md` describes it; empty is the shipped one |
| `workdir` | `tools` | where the binaries, the book and the games are |
| `pairs` | required | rounds to play, each the same opening from both sides |
| `shards` | required | how many shards the match is split across |
| `shard` | required | which one this is, from zero |
| `seed` | required | picks the region of the book the match plays |
| `batches` | `1` | batches of a sequential test that share this seed |
| `batch` | `0` | which one this is, from zero |
| `prior_pairs` | empty | the pairs an earlier run of the test played, and the opening after them |
| `time_control` | required | the time control, as fastchess reads it |
| `candidate_time_control` | empty | a clock for the candidate alone |
| `hash_mb` | `256` | the hash each engine is asked for |
| `concurrency` | `2` | games played at once |
| `startup_ms` | `20000` | how long an engine is given to answer |
| `max_match_minutes` | required | the wall clock cap |

## Outputs

| output | what it is |
| --- | --- |
| `book_file` | the file fastchess was given |
| `book_format` | what it read that file as |
| `openings` | how many openings the file holds |
| `start` | the opening this shard started at |
| `next_opening` | the opening after the whole batch's last one |
| `stopped_by` | whether fastchess reached the game count or the cap took it |

The same values are written to the job's environment, in capitals (`START`,
`STOPPED_BY`). A composite action that failed part way hands back no outputs,
and a manifest written with `if: always()` still wants them.

## What it leaves in `workdir`

`games.pgn`, fastchess's own output in `result.txt`, and `config.json`. Keeping
them is the caller's to do, with a step of its own that uploads them.

## Keeping openings apart

The shards of a batch take consecutive slices of the book from a start the seed
picks. Every opening of a pooled match has to be played by one shard alone, so:

- Batches chained in one run share a seed and need `batch` and `batches`.
- A test carried on in another run needs `prior_pairs` with the opening in it,
  in every batch. Pass `next_opening` to `summarise-match` and its `carried`
  output has the right form, as in `4,18,72,38,18@20168`. The seed and the
  batch are then not read.

## The cap

A shard that reaches `max_match_minutes` is asked to stop and keeps the games
it has. That is a warning and not a failure, since the summary pools whatever
arrived.
