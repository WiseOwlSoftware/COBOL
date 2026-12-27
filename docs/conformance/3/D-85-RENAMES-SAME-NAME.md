- **D-85-RENAMES-SAME-NAME — "the same data-name" in RENAMES is the same item, not the same word, at COBOL-85.** This entry speaks for COBOL-85. "The same data-name" in RENAMES is the same item, not the same word.
  <!-- maintainers: Row `1985-SR-VI.5.11.3-4`. --> The rule is that data-name-2 and data-name-3 "cannot be the same data-name" (`§1985:VI.5.11.3 SR4`). This compiler
  refuses `RENAMES A THRU A` and accepts `RENAMES A OF G1 THRU A OF G2`, two different items that share a word, as GnuCOBOL
  does (`cobc/field.c#cb_validate_renames_item` compares the two resolved items; read in the source of GnuCOBOL 3.3-dev, not run). Decided by the order of precedence (the text leaves the choice, GnuCOBOL decides). <!-- maintainers: Witnesses: `conformance:cases/VI.5.11@1985-RENAMES-CLAUSE/pb5870_renames_same_word_two_items_85` (the ruling's probe
  `r4c.cob`, made a case) pins the two-item arm; `conformance:cases/13.18.45-RENAMES/pb1283_renames_legal` is the row's own
  case. -->
