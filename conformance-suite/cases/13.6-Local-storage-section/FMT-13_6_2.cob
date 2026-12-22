      *>--- conformance-case
      *> id: FMT-13_6_2
      *> rules: [FMT-13.6.2, GR-8.5.1.2-p3, 2014-FMT-13.2.1,
      *>    2014-FMT-13.6.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.6.2 (Local-storage section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSDEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LS-COUNT-E PIC Z9.
       01  LS-NUM-E PIC ZZ9.
       LOCAL-STORAGE SECTION.
       77  LS-COUNT PIC 9(2) VALUE 3.
       01  LS-MAX CONSTANT AS 7.
       01  LS-REC.
           05  LS-NAME PIC X(5) VALUE "ALPHA".
           05  LS-NUM  PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD LS-MAX TO LS-COUNT
           MOVE LS-COUNT TO LS-COUNT-E
           DISPLAY LS-COUNT-E
           DISPLAY LS-NAME
           MOVE LS-NUM TO LS-NUM-E
           DISPLAY LS-NUM-E
           DISPLAY LS-REC
           STOP RUN.
