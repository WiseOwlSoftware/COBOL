      *>--- conformance-case
      *> id: SR-13_18_63_3-23
      *> rules: [SR-13.18.63.3-23]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR23 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.63.4 GR12) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  R OCCURS DYNAMIC FROM 2.
               10  E PIC X OCCURS 3
                   VALUE "A" "B" "C" FROM (1 1) TO (1 3).
       PROCEDURE DIVISION.
           DISPLAY E(1 1) E(1 2) E(1 3)
           STOP RUN.
