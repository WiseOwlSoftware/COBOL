- **D-RW3 — the COBOL-85, 2002 and 2014 reservation flags, and how they meet the removed-construct rows .** Each edition's flags are its own list: §1985:IV.8, §2002:8.9,
  §2014:8.9 and §2023:8.9, and an ISO text outranks GnuCOBOL (CLAUDE.md rule 1). The 2002 list is transcribed from the
  post-ballot text (`tests/version-matrix/reserved-words-2002.json`, words only), with one correction from the same text: ALIGNED,
  which its Annex F.1 item 6 lists among the reserved words 2002 added and its 13.16.1 defines, though its §2023:8.9 omits it.
  `scripts/gen-reserved-words.ps1` reads the other three from the transcriptions in `specs/`; GnuCOBOL's 85 and 2002 lists are
  cross-checks and set no flag. They also reserve
  implementor words (§2023:4.2.10 GR3 allows "additional reserved words as nonstandard extensions" only as documented
  extensions; WiseOwl COBOL adds none), so POSITION, PROCEED, WORDS, COBOL, the DEBUG-n registers and SEGMENT-LIMIT are
  data-names from 2002 on, COMMUNICATION from 2014 on, and NEGATIVE-INFINITY and POSITIVE-INFINITY at every edition.
  PHYSICAL is a data-name at every edition too: LENGTH and BYTE-LENGTH have it as a keyword after argument-1 from 2014
  (§2014:15.46.1, §2023:15.50.2), and neither §2014:8.9 nor §2014:8.10 lists it.
  ISO Annex E.2 item 25 ("The following reserved words have been added", `cite.py --check E.2 "The following reserved
  words have been added"` → OK) speaks about one edge only, because E.1 lists "the substantive changes between the
  previous COBOL standard and this" one (`cite.py --check E.1 "substantive changes between the previous COBOL standard
  and this"` → OK): its 16 words were user-defined at 2014, which the generator ASSERTS of the §2014:8.9 list, as it asserts that the list holds every other word of §2023:8.9. SEND, RECEIVE
  and END-RECEIVE are on the 2002 §2002:8.9 list, like the rest of the communication facility's vocabulary (CD, DISABLE,
  ENABLE, PURGE, …), obsolete there and removed at 2014. ORDER is reserved at 85 as well: the 1985 standard's own list holds it (§1985:IV.8, the 85 flag's source, with GnuCOBOL's 85 list its net), the 2002 standard's Annex F.1 item 6 (printed page 835 of its
  post-ballot text, "The following reserved words have been added") does not name it among the words 2002 added although
  the same text's 8.9 list holds it, and `scripts/gen-reserved-words.ps1` asserts that for EVERY 8.9 word
  (`reserved-words-2002.json` `addedByAnnexF1`: a 2002 word the item does not name must be in the 85 source). An earlier revision cleared ORDER at 85
  on a "CCVS proof" that misread ST127A, which spells SORT's `WITH DUPLICATES IN ORDER` keyword and declares no data item ORDER.
  ORDER therefore has no free edition, so its `cobol-words.json` row carries no `keywordWhereFree` determination (the one way to free
  a word, `>>COBOL-WORDS UNDEFINE`, withdraws "any syntax requiring the use of" it, §2023:7.3.10.4 GR3, `cite.py --check 7.3.10.4
  "any syntax requiring the use of the COBOL word that is the content of literal-3 shall not be available"` → OK) and the generator refuses
  such a determination on a word reserved at every edition. A word's reservation and its construct's availability are TWO
  facts: SEGMENT-LIMIT and COBOL leave the 2002 list with their constructs (VCR row 7.8), so each is a data-name from
  2002 on, and COBOL a compiler-directive word as well at 2023 (§2023:8.3.2.1 SR2, §2023:8.12). GnuCOBOL's 3.2 dialect files date
  the PADDING CHARACTER clause: obsolete 2002 (COBOL0903), removed 2014 (VCR row 7.20). ⚠ DETERMINATION (owner may
  overturn; the editions' lists are the flags; the clause rows are the determination): pinned by the version-matrix rows
  `receive-as-user-word`, `end-receive-as-user-word`, `segment-limit-removed-2002`, `padding-character-removed-2014`,
  the negatives `user-word-receive` / `user-word-end-receive` (85 2002 2023), `pb4297-position-reserved-at-85` and
  `pb4297-communication-reserved-85-2002`, and
  `conformance:cases/8.3.2-COBOL-words/pb4297_1985_words_user_defined_from_2002` (2002 2014 2023),
  `…/pb4297_communication_user_defined_from_2014` (2014 2023), `…/pb4297_infinity_words_user_defined` (every edition), `…/pb7732_physical_user_defined` (85 2014 2023),
  `conformance:cases/15.50.4-Returned-value-rules/pb7732_length_of_item_named_physical` (2014 2023), `pb3957-order-reserved-at-every-edition` (85 2002 2014 2023)
  and `conformance:cases/_unassigned/pb656_padding_character_obsolete_2002`.
