      *>--- conformance-case
      *> id: 2002-GR-13_16_42_3-2
      *> rules: [2002-GR-13.16.42.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.3 GR2 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-REC PIC X(4) VALUE "ABCD".
       01 B-REC REDEFINES A-REC PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY B-REC
           MOVE "WXYZ" TO B-REC
           DISPLAY A-REC
           STOP RUN.
