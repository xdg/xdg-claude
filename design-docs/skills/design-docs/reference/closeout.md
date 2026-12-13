# Closeout

Not a rung. The step that runs at two moments: when an inchstone's
acceptance criteria are met, and when a milestone's last inchstone is
accepted. Its job is to make insight flow up the ladder, which otherwise
happens only by accident.

**Reads on entry:** the spec or design being closed, its run log, the plan,
the decision log, every living doc the work touched, and the tests the work
added. **Feeds on exit:** the living docs, the decision log, the PRD, and a
test suite with one proof per rule.

## North Star

**Closeout asks one question: what did this work teach that is not yet
written where it will be found?** Structure that now exists in code, a
choice made mid-implementation, a need the user discovered, a rule that
turned out to be permanent. Each has a living home; closeout moves it
there and then freezes the historical record.

This step exists to remind the author to move findings into living docs;
without an explicit step, nobody does. A closeout
that finds nothing to move is a legitimate result.

Closeout has one housekeeping duty beside the harvest: the tests. Acceptance
is the only moment when someone knows which new tests prove the same rule
twice, so the duplicates are removed here or never.

## Procedure

Every step is a proposal. Draft the full set of moves as a numbered list,
present it, and wait. Apply only what is approved.

1. **Read the run log against the criteria.** Confirm each criterion has a
   passing run. Anything unmet is not closed; stop and say so.
2. **Consolidate the tests.** Acceptance work adds a test per criterion at
   whatever layer the work happened to be in, so one rule ends up proven at
   several. The run log already records that each criterion passed; the
   suite's remaining job is to catch regressions, and every duplicate is
   code each later change must read and update. For each test the work
   added:
   - Name the layer that owns the rule (pure function, store, route, view).
     Keep the proof there. At each layer above it keep one wiring case,
     and propose deleting the rest.
   - A property that shared middleware or a shared helper enforces
     (admission, CSRF, cache headers, a common refusal) is proven by one
     sweep or table over every route. Add the new route to the sweep and
     propose deleting its per-route copy. If no sweep exists and this is
     the third per-route copy, propose writing one.
   - Near-copies that differ in one input become one table.
   - A test that stages a failure the project's threat model accepts, pins
     call counts or wire format, or covers a one-off tool that has now run,
     is proposed for deletion, with the tool where that applies.
   - Retitle tests named for a criterion, phase, or spec section after the
     behavior they prove.

   A test the project's rules mandate (an owner-scoping proof, an
   unregistered-subject case) stays, once. Each proposed deletion names
   the surviving test that covers it.
3. **Harvest structure.** Components, boundaries, keys, invariants, and
   enforcement points that the work settled go to Architecture, DataModel,
   or CodeMap (whichever the project's doc index names). Move, do not
   copy: the historical doc keeps the argument, the living doc keeps the
   fact, and a citation joins them.
4. **Harvest rationale.** A choice made during implementation that was
   between live alternatives, and is not yet in the decision log, gets an
   entry (`decision-log` if installed).
5. **Apply the repair rule.** For each decision the work made, ask whether
   it binds more than one thing below its current rung. If it does, propose
   moving it up: a spec-level choice that every later inchstone must honor
   belongs in the design; a design mechanism that any future solution must
   keep belongs in the PRD as the rule and its reason.
6. **Harvest needs.** Discovered requirements, and rule-level guarantees the
   user now relies on, go to the PRD as amendments (`prd.md`, Amending).
7. **At milestone close, read the scope thesis.** For a feature: state how
   the user experience changed, in one paragraph, and whether the PRD's
   reading of the requirements still holds. For an experiment: state the
   result and which requirement it confirms, revises, or kills. Either may
   produce no PRD change; say so explicitly rather than skipping.
8. **Freeze.** Set status Accepted (spec) or Complete (design), note the
   date in the header changelog, and mark the file read-only in whatever
   way the project uses (a header line, a directory move, file mode).
   Corrections after this point go to living docs; the frozen file gets at
   most a one-line "superseded by" pointer.
9. **Delete the plan.** TODO.md and any per-inchstone plan are ephemeral.
   Anything in them worth keeping was harvested above.
10. **Report** what moved where, which tests were consolidated, what was
    frozen, and what was deleted.

## Anti-patterns

- **Copying instead of moving.** Two statements of one fact drift apart.
- **Editing a frozen doc.** The correction belongs in a living doc; the
  frozen doc gets a pointer at most.
- **"Complete" as a build status.** Exit criteria prove the build. Step 7
  proves the slice did what it was for.
- **Harvest as a wall of new prose.** A living doc gains the facts the work
  settled, in the doc's existing voice and length. If the harvest doubles
  the Architecture doc, it is carrying the argument, which belongs in the
  frozen design.
- **Keeping a test because a criterion named it.** The run log is the
  record that the criterion was met. A second proof of the same rule at
  another layer guards nothing new.
- **Deleting a test with no named survivor.** Consolidation removes
  duplicates, not coverage.
- **Skipping the repair rule** because placement felt right at draft time.
  It could not have been known then.
- **Closing with unmet criteria** because the remainder "is small."

## Rules

- Propose, then wait. No move, freeze, or deletion without approval.
- Move, do not copy; cite the frozen doc from the living one.
- Match the project's freeze convention; propose one if none exists.
- One proof per rule, at the layer that owns it; mandated tests stay.
- A closeout that changes nothing is reported, not silently skipped.
