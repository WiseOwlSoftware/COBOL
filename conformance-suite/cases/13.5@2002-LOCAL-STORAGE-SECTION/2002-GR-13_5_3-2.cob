      *>--- conformance-case
      *> id: 2002-GR-13_5_3-2
      *> rules: [2002-GR-13.5.3-2, 2014-GR-13.6.3-2,
      *>    2002-GR-13.16.61-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.5.3 GR2 (Local-storage section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LS-NUM-E PIC ZZ9.
       LOCAL-STORAGE SECTION.
       01 LS-NUM PIC 9(3) VALUE 42.
       01 LS-TXT PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           MOVE LS-NUM TO LS-NUM-E
           DISPLAY LS-NUM-E
           DISPLAY LS-TXT
           STOP RUN.
