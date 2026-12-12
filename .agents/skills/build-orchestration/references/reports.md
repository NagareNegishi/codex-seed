# Reports — demand and consume

Each agent defines its own format; demand it back as the final message with a
first-line `route:` token. Act on `route`, never on a section's presence or the axis
verdict word. Tokens, `+`-combinable: `accept` consume as-is · `fix` → fix unit ·
`decide` a call pends · `redrive` respawn/escalate.

**Unroutable report** — a final message with no report envelope, no `route:` line, or
a token outside that agent's legal set is treated as `redrive`. Respawn or escalate;
never infer a route from the sections, and never act on the prose. The
`route-guard.sh` validator normally catches these first, but it fails open on its own
faults, so this rule is what backs it.

Legal tokens per agent, and the consumption behind them:

- **Advisers** — `accept` \| `fix` \| `decide` \| `fix+decide` \| `redrive`. `fix`: batch the
  `fix`-tagged problems into fix units by severity, each dispatched to an implementer with its
  `directions`; `high`/`medium` block finalize, `low` → build-log as unresolved risk. `decide`:
  surface to the user, never an implementer. `redrive` / an `Out of scope` entry naming an
  unreviewed area: restage that input and respawn, or record the uncovered axis.
- **blackbox-tester** — `accept` \| `decide` \| `redrive`. `Findings` are spec gaps
  you resolve (that's the `decide`), never an implementer's; always consume `Open`.
- **whitebox / mcdc-tester** — `accept` \| `fix` \| `decide` \| `fix+decide` \|
  `redrive`. The tests land on any non-`redrive` route. `fix`: route `Findings`
  (real bugs) to a fix unit — a `Suite` xfail/skip parked on a `Finding` is one such
  bug. `decide`: an `Open` item pends — always consume it. `redrive`: the suite
  wouldn't run → respawn.
- **implementer** — `accept` \| `decide` \| `accept+decide` \| `redrive`. `accept`:
  `Build` passed, no `Open` → integrate the unit. `accept+decide`: integrate too —
  the code still merges — but an `Open` call pends, resolve it. `decide` (bare): it
  stopped before a passing build → do **not** integrate; resolve the `Open` blocker,
  then send the implementer back to finish. `redrive`: `Build: fail` → escalation
  ladder.
- **alternatives-explorer** — `accept`. Take the single `Recommendation` into a
  design decision, then a fix unit.
- **debugger** — `fix` \| `decide` \| `fix+decide` \| `redrive`. `fix`: `Root cause`
  + `Fix location` feed the next fix unit; `redrive` is no-repro (`Root cause:
  none`), an escalation.
