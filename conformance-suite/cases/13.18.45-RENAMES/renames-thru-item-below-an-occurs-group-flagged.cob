      *>--- conformance-case
      *> id: renames-thru-item-below-an-occurs-group-flagged
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3, 1985-SR-VI.5.11.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: renames_thru_item_of_a_group
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR3: "Data-name-1, data-name-2 and data-name-3
      *> shall not be subject to any OCCURS clauses." (§2014:13.18.45.2
      *> SR3 is the same; §2002:13.16.43.2 SR3 and §1985:VI.5.11.3 have
      *> it as an item with an OCCURS clause or subordinate to one.) C
      *> has no OCCURS clause itself; it is subordinate to T, which has
      *> one. Fails if only the entry of data-name-3 is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENSUBO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  B PIC X VALUE "B".
           05  T OCCURS 2 TIMES.
               10  C PIC X VALUE "C".
<<     66  X1 RENAMES B THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
