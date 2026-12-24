# `actions/summarise-gauntlet`

Pools every rung of a gauntlet, fits a rating against the ladder and writes the
run's summary.

```yaml
- uses: aywrite/mache/actions/setup@<sha> # v0.9.0
  with:
    estimator_only: true
- uses: actions/download-artifact@<sha> # v8.0.2
  with:
    path: rungs
- uses: aywrite/mache/actions/summarise-gauntlet@<sha> # v0.9.0
  with:
    engine_name: new
    candidate_sha: ${{ needs.plan.outputs.candidate_sha }}
    ladder_spec: ${{ needs.plan.outputs.spec }}
    rungs: ${{ needs.plan.outputs.count }}
    time_control: 10+0.1
```

## Inputs

| input | default | what it is |
| --- | --- | --- |
| `games` | `rungs` | the directory the artifacts were downloaded into; every `games.pgn` under it is counted |
| `engine_name` | required | the name the engine played under |
| `candidate_sha` | required | the commit it was built from |
| `ladder_spec` | required | the opponents as `name:rating`, which is `plan-ladder`'s `spec` |
| `rungs` | required | how many rungs were asked for |
| `time_control` | required | the time control the games were played at |
| `rating_list` | the ccrl blitz list, as a link | the list the opponents' ratings come from |
| `scale` | `ccrl blitz` | the same list in plain text, for the `line` output |
| `rating_time_control` | empty | the control those ratings were measured at, named in the summary's caveat |
| `provenance` | empty | a paragraph saying where the games are kept |

## Outputs

| output | what it is |
| --- | --- |
| `line` | the one line a release note carries |

A ladder read off another list has to change `rating_list` and `scale`
together, or the summary names one list and the line another.

The rating is a placement and not a measurement of the kind a strength match
makes. [The statistics](https://aywrite.github.io/mache/statistics/#reading-a-rating-estimate)
says why no number of games fixes that.
