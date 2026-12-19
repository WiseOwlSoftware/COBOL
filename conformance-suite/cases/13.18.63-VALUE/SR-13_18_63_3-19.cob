      *>--- conformance-case
      *> id: SR-13_18_63_3-19
      *> rules: [SR-13.18.63.3-19]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR19 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB-GRP.
           05  TAB-EL PIC 9 OCCURS 4 TIMES
               VALUE 1 2 FROM (1) 3 4 FROM (3) TO (4).
       01  TAB-EL-E1 PIC X.
       01  TAB-EL-E2 PIC X.
       PROCEDURE DIVISION.
           DISPLAY TAB-GRP
           MOVE TAB-EL (2) TO TAB-EL-E1
           DISPLAY TAB-EL-E1
           MOVE TAB-EL (3) TO TAB-EL-E2
           DISPLAY TAB-EL-E2
           STOP RUN.
