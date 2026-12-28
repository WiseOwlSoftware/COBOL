## PB7141 addendum (2026-12-13): the pin of an implementor-only row may be a test of either tree, accepted or refused at the edition

The decision required the pinning test to be a `cases/` test that accepts the edition. Applying it to the 31 upheld PB7024
rulings showed that rule was wrong in two ways:
- A choice that belongs only to the implementor is Wise Owl's alone, so its test belongs to the `wiseowl/` tree. Only that
  tree allows compile options (a listing), library folders and servers. Several such pins were already there
  (`pb5926_when_compiled_listing_heading_85`, `pb5473-copy-every-text-qualified`).
- Wise Owl's choice for ENTER (§1985:I.1.5.2.5.5 makes it optional) is to refuse it, so the only test that can pin it is
  a refusal test.

`obligations.classify` now takes as the pin any test of either tree that names the row and either accepts it at the
edition or is refused there by Wise Owl. Design section 6.1 is updated in the same change.

The review leads on the landing (R2-1, R2-2):
- `audit_doc_citations.py`'s PAIRS arm reports a missing paired register instead of skipping it.
- The docs say a register entry's quote must lie in the cited clause, or in its rule when the citation names one. A
  ruling may cite a whole paragraph: Part I's module optionality has no rule numbers.
