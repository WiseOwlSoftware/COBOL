      *>--- conformance-case
      *> id: SR-13_18_44_3-4
      *> rules: [SR-13.18.44.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR4 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A.
             10 A1 PIC X(2) VALUE "AB".
             10 A2 PIC X(2) VALUE "CD".
          05 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY B
           MOVE "WXYZ" TO B
           DISPLAY A2
           DISPLAY A1
           STOP RUN.
