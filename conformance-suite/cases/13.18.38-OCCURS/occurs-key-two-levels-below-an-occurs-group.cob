      *>--- conformance-case
      *> id: occurs-key-two-levels-below-an-occurs-group
      *> rules: [SR-13.18.38.3-4, 2014-SR-13.18.38.2-4,
      *>     2002-SR-13.16.36.2-4, 1985-SR-VI.5.8.3-12]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-key-two-levels-below-an-occurs-group-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR4: if data-name-2 is subordinate to a group
      *> item that is subordinate to the entry containing the OCCURS
      *> clause, "that group item shall not contain an OCCURS clause."
      *> The key K stands in the group H, which has none, and H in the
      *> group G, which has one. Fails if the immediate group of the
      *> key alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCK2LG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY K. 10 G OCCURS 2. 15 H.
                    20 K PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
