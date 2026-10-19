# Towards a CSLib contribution: status and checklist

This repository is a **staging package**, not a fork of CSLib. It depends on
`cslib` via Lake (`[[require]] name = "cslib"`) only so that `PetriNet/` can be
developed and tested against the actual library tree. Once the content is
mature, the files will be physically moved into a fork of
[`leanprover/cslib`](https://github.com/leanprover/cslib), not copy-pasted
into a PR from here.

Source of truth consulted: the vendored `CONTRIBUTING.md` at
`.lake/packages/cslib/CONTRIBUTING.md` (revision `main` at the time of
writing — it may have changed; re-check before the PR).

## Where this should live in CSLib

Petri nets are listed in `CONTRIBUTING.md` as a welcome area, alongside CCS and
the pi-calculus, under "Programming Languages, Models of Computation and Interaction".
CCS is the closest precedent and lives in `Cslib/Languages/CCS/` with
`Basic.lean` (syntax/definitions) + `Semantics.lean` (`LTS` instance) +
`BehaviouralTheory.lean` (equivalences).

Proposed final location:

```
Cslib/Languages/PetriNet/Basic.lean       (our PetriNet/Basic.lean)
Cslib/Languages/PetriNet/Semantics.lean   (our PetriNet/Semantics.lean)
CslibTests/PetriNet.lean                  (our PetriNetTests/PetriNet.lean)
```

Namespace: `Cslib.PetriNet` (same pattern as `Cslib.CCS`), with `PTNet`
nested inside to allow dot notation (`N.Enabled`, `N.fire`, etc.).
This convention is already applied in the local code, so the migration should
essentially be an `mv`, not a rewrite.

## Conventions already applied locally

- [x] Copyright header + `Authors:` in every `.lean` file.
- [x] `module` / `public import` / `@[expose] public section` in the library
      files (`PetriNet/Basic.lean`, `PetriNet/Semantics.lean`) — confirmed
      to be the pattern in 158/160 files of the actual CSLib, not optional.
- [x] The test file uses plain `import` (not `module`), like the actual
      files in `CslibTests/`.
- [x] `namespace Cslib.PetriNet` (not a generic `namespace Cslib`) — matches
      `Cslib.CCS`, `Cslib.LTS`, etc.
- [x] Docstring on every public `def`/`theorem`/`structure`.
- [x] Module doc (`/-!  # Title ... ## Main definitions ... ## References -/`)
      at the top of every library file.
- [x] `@[ext]` on `structure PTNet`.
- [x] Zero `sorry`.
- [x] `LICENSE` (Apache 2.0, copied from the actual CSLib).

## Pending — can only be run from inside an actual CSLib fork

The tools below are scripts/executables of the **`cslib` package itself**
(`lean_exe` in its lakefile) — they make no sense run here, because they look
at the import graph of the root module `Cslib` specifically, not at a
dependent package like this one. Confirmed by reading `.lake/packages/cslib/scripts/CheckInitImports.lean`.

- [ ] `lake exe checkInitImports` — checks that every module under `Cslib.*`
      imports `Cslib.Init` transitively. Our files already import
      `Cslib.Init` (directly in `Basic.lean`, transitively in
      `Semantics.lean`), but this is only *truly verifiable* once the
      files are physically under `Cslib/`.
- [ ] `lake exe mk_all` — regenerates `Cslib.lean` including the new files.
- [ ] `lake shake --add-public --keep-implied --keep-prefix` — minimizes imports.
- [ ] `lake lint` / `#lint` (environment linters, inherited from Batteries/Mathlib).
- [ ] `lake exe lint-style` (`--fix` fixes automatically) — text/style linter.
- [ ] `lake test` — currently only validated via `lake build PetriNet PetriNetTests` in this
      package; the actual one uses `testDriver = "CslibTests"` in CSLib's lakefile.

**Do not skip this step because it seems redundant** — we already found a real bug (`def`
vs `abbrev` in `Enabled` breaking `Decidable` in the tests) and a real `lean_lib`
name collision (our local `CslibTests` clashing with the `CslibTests` of the
`cslib` package itself as a dependency) just by running the build here. It is likely
that the actual linter/shake will find more.

## Observed precedents (investigated on 2026-07-10)

Zulip is an SPA — the threads cannot be read with a simple fetch (only the page
shell is returned without login). What happened was reconstructed from the comments on the
GitHub PRs, which link to and summarize the discussions.

**Not every large contribution goes through a formal prior Zulip discussion.** PRs such as
[#400](https://github.com/leanprover/cslib/pull/400) (complexity theory) and
[#404](https://github.com/leanprover/cslib/pull/404) (cryptography, draft) —
new areas, with no overlap with Mathlib — were opened directly as PRs (one
of them as a draft), with no visible prior coordination thread. The technical
discussion (API design, motivation, related third-party PRs) happened
entirely in the comments of the PR itself, iteratively.

**When there was a real prior Zulip discussion, it was because the area is contentious.**
[PR #503](https://github.com/leanprover/cslib/pull/503) ("basic graph
definitions") is the opposite case: it generated a
[dedicated Zulip thread](https://leanprover.zulipchat.com/#narrow/channel/513188-CSLib/topic/New.20graph.20definitions)
because it deliberately diverges from Mathlib's graph definitions, and there was
a competing PR (#427) with a different approach. A reviewer went as far as
writing "I really do not feel that the Zulip thread has converged on
accepting this PR" — months later (thread from May, still unmerged in
July), with `CHANGES_REQUESTED` from one maintainer and `APPROVED` from another at the
same time. There is also a recurring online CSLib meeting besides
Zulip — one of the maintainers explicitly asked that the meeting summary
be posted back to the Zulip thread, "especially when there is already
an ongoing thread".

**Pattern of the PR itself**, taken from `#503`: it opens with a **Design** section
explaining the choices and comparing them with alternatives (Mathlib, competing
PR) — not just "what" but "why this way and not the other". This
matters more for a contentious area, but is a good habit in any case.

**Governance structure** (`GOVERNANCE.md`): steering committee (vision/
funding) + maintainer team, with a lead maintainer, technical leads,
"area maintainers" owning specific areas (currently: lambda calculus,
algorithms/data structures, logic, CI/CD), and reviewers. There is currently no
obvious area maintainer for "models of concurrency" other than
Fabrizio Montesi himself (author of CCS) — it is worth addressing the proposal to him or to the
general channel, not to a specific "Petri nets" person.

**Practical conclusion for us**: Petri nets do not compete with anything existing in
Mathlib or CSLib (confirmed: no issue/PR mentioning "petri"), so the most
likely scenario is that of #400/#404 — open with a lean proposal (our
`PROPOSAL.md` already serves) and let the technical iteration happen in the PR
comments, without waiting for a formal Zulip consensus before writing more code.
It is still worth posting `PROPOSAL.md` — it is quick and cheap, and covers the recommendation
in `CONTRIBUTING.md` — but it is not the bottleneck I expected before looking at the
actual precedents.

## Before opening the PR

- [ ] **Coordinate first.** `CONTRIBUTING.md` explicitly asks for prior
      discussion (Zulip or issue) for "new foundational frameworks" before
      investing in a full PR — `PTNet` qualifies, but see "Observed
      precedents" above: in practice, for an area with no overlap/dispute
      such as Petri nets, this tends to be quick, not a long blocker.
      Draft in [`PROPOSAL.md`](./PROPOSAL.md), not posted yet.
- [ ] Check that there is no existing issue/PR on Petri nets in CSLib — checked
      via `gh issue/pr list --repo leanprover/cslib --search "petri"` on
      2026-07-09: nothing found.
- [ ] PR title with mandatory prefix: `feat: ...` (or `fix`, `doc`,
      `style`, `refactor`, `test`, `chore`, `perf`).
- [ ] **Disclosure of AI usage in the PR description — mandatory** (Mathlib
      policy, referenced in CSLib's `CONTRIBUTING.md`). Draft:

  > This PR was developed with assistance from Claude Code (Anthropic,
  > Claude Sonnet models). Claude Code was used to draft the initial `PTNet`/`LTS`
  > formalization, to review and fix a definitional-transparency bug
  > (`Enabled` needed to be `abbrev`, not `def`, for `Decidable` instance
  > synthesis in `decide`-based tests), to add the `toLTS_deterministic` and
  > `reachable_iff_canReach` results connecting `PTNet.Reachable` to CSLib's
  > `LTS.CanReach`, and to restructure the files to match CSLib's `module`/
  > `public import` convention. All Lean code was compiled and reviewed by a
  > human (Luis Henrique Costa Neto) before inclusion.

## Decisions

- **Decided (2026-07-16): the initial PR covers only `Basic`/`Semantics`**
  (definition + connection to `LTS`), without `BehaviouralTheory.lean`. Behavioural
  theory (bisimulation preserved by transformations, etc.) is left for
  a subsequent PR, if it makes sense.
- Open: is it worth proposing safety/boundedness/place invariants as the
  next step within the same working group, or is that a conversation for after
  the initial coordination?
- **Update (2026-07-20): the EOS/dissertation formalization was moved
  here** (`EOS/Basic.lean`, `EOS/Equivalence.lean`, namespace `Dissertation`,
  reusing `Cslib.PetriNet.PTNet` instead of a duplicated local `PTNet`
  struct — the duplicate in `LeanExample/Dissertation/PetriNet.lean` was
  removed). It previously lived in `LeanExample`, a separate repository. It remains
  **out of the scope of the initial PR** to CSLib, which still covers only
  `Basic`/`Semantics` (see the decision above) — the main theorem
  (`eos_bisimulation`) is proved, zero `sorry`, clean build
  (`lake build EOS`).
