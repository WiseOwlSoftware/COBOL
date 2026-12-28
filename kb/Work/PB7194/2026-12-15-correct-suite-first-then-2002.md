## PB7194 addendum: the suite is made 100% correct before any compiler fix; 2002 is written beside the fixes, reusing earlier tests

**Owner, 2026-12-15:** "After you've written all 1985 test suite cases, and determinate whether a failure is a test case
failure or not, then rewrite the test case correctly. We get to 100% correct test cases first. Note that a compilation
failure may be the correct test case result if it's a negative test case. Once 100% of 1985 test suite is written and
validated as correct as intended, do you move onto correcting compiler bugs raised by the test suite. In parallel with
correcting any compiler bugs, you should start concurrently with writing the 2002 test suite. Note that for each later
edition, we should reuse a prior edition test case when it applies 100% correctly in the later edition. Let's not
duplicate test case effort for features remaining identical across multiple editions."

**The order, refined:**

1. **Write** every 1985 test.
2. **Validate** each Wise Owl failure: is the test or the compiler wrong? Every incorrect test is rewritten, until the
   1985 suite is 100% correct as intended. A test is judged against its own expectation. For a negative test (a refusal
   or flagged test) a compile failure is the correct result, so it fails only when Wise Owl accepts what it must reject.
3. **Fix** the compiler bugs the validated suite raises, only after step 2 is complete, grouped by feature area.
4. **Write the 2002 suite** concurrently with step 3, and each later edition the same way. A test of an earlier edition
   that applies unchanged at a later one is placed at that edition (DESIGN-conformance-suite.md §3.5, the test's
   editions), never written again. A new test is written only for a feature the later edition adds or changes.

**One test, every edition it fits; the edition differences stated, not duplicated** (owner, 2026-12-15, with the
example of a keyword 2002 adds to a 1985 statement: an error at 85, accepted at 2002; "You can generalize these
examples and guidance across all test cases for all editions"). For every test of every edition:

- A test is written once and placed at every edition where it holds unchanged (`accept: {from: <edition>}`), so a new
  edition inherits it; it is never copied into a later edition's suite.
- **Syntax a later edition adds** (a new phrase, keyword or format): the test that writes it is accepted from that
  edition. At each earlier edition the same source is a negative case: a flagged twin of the control written without it
  (`at:` the earlier editions, kind `syntax`), whose correct result is the diagnostic. A **removed** facility is the
  mirror: accepted up to the edition before its removal, flagged after.
- **A rule whose effect changed** with the same source: one test, one expected output per edition where the outcome
  differs (`<id>.<edition>.out`), the row carrying its `variants` evidence.
- **Any edition difference is decided by each edition's own text**, cited (`§1985:`, `§2002:`, `§2014:`, `§2023:`) and
  `cite.py --check`ed; a test whose placement or expectation at an edition is not proven by that edition's text is not
  placed there.
- **A failure is judged against the expectation at that edition**: a diagnostic is the correct result at an edition where
  the test is flagged, and a failure where it is accepted.
