      *>--- conformance-case
      *> id: AR-15_61_3-1
      *> rules: [AR-15.61.3-1, RV-15.6-T21.55, 2014-RV-15.57.3-2,
      *>    2014-AR-15.57.2-1, RV-15.61.4-2, 2014-RV-15.6-T22.51,
      *>    RV-15.61.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.61.3 AR1 (MEDIAN function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 1.
       01 C PIC 9 VALUE 3.
       01 D PIC 9 VALUE 2.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MEDIAN(A B C) TO E
           DISPLAY E
           MOVE FUNCTION MEDIAN(A B C D) TO E
           DISPLAY E
           MOVE FUNCTION MEDIAN(7 4 9 4 1) TO E
           DISPLAY E
           STOP RUN.
