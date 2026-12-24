# `actions/summarise-match`

Pools every shard's games, estimates the difference between the two sides and
writes the run's summary. For a sequential test this is where it is judged.

```yaml
- uses: aywrite/mache/actions/setup@<sha> # v0.8.0
  with:
    estimator_only: true
- uses: actions/download-artifact@<sha> # v8.0.2
  with:
    path: shards
- uses: aywrite/mache/actions/summarise-match@<sha> # v0.8.0
  id: summary
  with:
    candidate: new
    candidate_sha: ${{ needs.plan.outputs.candidate_sha }}
    baseline: old
    baseline_sha: ${{ needs.plan.outputs.baseline_sha }}
    shards: 5
    time_control: 10+0.1
```

## Inputs

| input | default | what it is |
| --- | --- | --- |
| `games` | `shards` | the directory the artifacts were downloaded into; every `games.pgn` under it is counted |
| `candidate` | required | the name the candidate played under |
| `candidate_sha` | required | the commit it was built from |
| `baseline` | required | what the baseline is called |
| `baseline_sha` | required | the commit it was built from |
| `shards` | required | how many shards were asked for |
| `time_control` | required | the time control the games were played at |
| `sprt` | `false` | whether to judge a sequential test |
| `elo0` | `0` | the null the test is against |
| `elo1` | `5` | the alternative the test is against |
| `prior_pairs` | empty | the pairs the test has already played |
| `next_opening` | empty | `play-shard`'s output of that name, for a test that may carry on in another run |
| `sprt_model` | `logistic` | what the bounds are differences in, `logistic` or `normalized` elo |
| `alpha` | `0.05` | the chance of a wrong pass |
| `beta` | `0.05` | the chance of a wrong fail |
| `provenance` | empty | a paragraph saying where the games are kept |

## Outputs

| output | what it is |
| --- | --- |
| `line` | the one line a release note carries |
| `verdict` | `passed`, `failed` or `inconclusive`; empty when `sprt` is off |
| `carried` | the pairs of the whole test, which the next batch takes as `prior_pairs`; empty when `sprt` is off |

`verdict` and `carried` are in the job's environment as well, as `VERDICT` and
`CARRIED`.

## Carrying a test on

Another batch is wanted where `verdict` is `inconclusive`. Give it `carried` as
its `prior_pairs`, and the same bounds, model and error rates. The error rates
only hold for a test judged one way throughout, and nothing checks that it was.

## Missing shards

It pools the shards that arrived and says how many of them there were. It fails
only when there are none. Run it with `if: always()` so that one lost shard
does not lose the rest.
