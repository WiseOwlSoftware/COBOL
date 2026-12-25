      *>--- conformance-case
      *> id: occurs-over-a-depending-table-two-levels-down
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>    2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-over-a-depending-table-two-levels-down-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1 b): an OCCURS clause shall not be
      *> specified in an entry that has an occurs-depending table
      *> subordinate to it. §1985:VI.5.8.3 SR1b: "Has a variable
      *> occurrence data item subordinate to it."
      *> E is subordinate to G through the group H. The marked line
      *> holds the three entries.
      *> Fails if only the entries directly under G are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
<<         05 G OCCURS 2. 10 H. 15 E PIC X OCCURS 1 TO 3 DEPENDING N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
