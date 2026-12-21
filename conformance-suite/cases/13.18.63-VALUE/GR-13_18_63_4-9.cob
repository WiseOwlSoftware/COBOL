      *>--- conformance-case
      *> id: GR-13_18_63_4-9
      *> rules: [GR-13.18.63.4-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR9 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
           05 E1 PIC X(3) VALUE "ABC" OCCURS 3 TIMES.
       01 T2.
           05 G OCCURS 2 TIMES.
              10 N PIC 9(2) VALUE 42.
              10 C PIC X VALUE "Z".
       01  N-E1 PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY T1
           DISPLAY T2
           MOVE N (2) TO N-E1
           DISPLAY E1(3) N-E1 C(1)
           STOP RUN.
