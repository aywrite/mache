# `actions/plan-shards`

Works out the shard list and the pairs each shard plays, and refuses a match
that could not be played or judged before a runner builds an engine for it.

```yaml
- uses: aywrite/mache/actions/plan-shards@<sha> # v0.8.0
  id: plan
  with:
    games: 500
    shards: 5
    book: 8moves_v3
    max_match_minutes: 150
```

## Inputs

| input | default | what it is |
| --- | --- | --- |
| `games` | required | games in the match, or in one batch of a sequential test |
| `shards` | `1` | how many jobs to split them across |
| `sprt` | `false` | whether this is a batch of a sequential test |
| `elo0` | `0` | the null the test is against |
| `elo1` | `5` | the alternative the test is against |
| `prior_pairs` | empty | the pairs the test has already played, as the last summary printed them |
| `book` | required | the book name the run asked for |
| `book_table` | empty | the book table, as `actions/setup/README.md` describes it; empty is the shipped one |
| `max_match_minutes` | required | the wall clock cap a shard plays under |

## Outputs

| output | what it is |
| --- | --- |
| `pairs` | the pairs each shard plays |
| `shards` | the shard list as json, for a matrix to read with `fromJSON` |
| `count` | how many shards there are |
| `book` | the book name, once the table has been asked whether it knows it |
| `play_timeout` | minutes to give a play job, half an hour over the cap |

A shard plays whole pairs, so a run plays a little under what it was asked for
when the games do not divide evenly.

## What it refuses

- Fewer games than one pair for each shard.
- A book the table does not know.
- `elo0` and `elo1` that are not numbers, or an `elo0` that is not below
  `elo1`. They are not read when `sprt` is off.
- `prior_pairs` that is not five counts, with or without `@` and an opening.
- `prior_pairs` when `sprt` is off. Only a sequential test reads them, so the
  pairs already played would be left out of the result.
