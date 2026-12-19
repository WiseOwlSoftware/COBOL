      *>--- conformance-case
      *> id: FMT-13_16_2
      *> rules: [FMT-13.16.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.2 (Data description entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(3) VALUE "ABC".
          05 B PIC X(2) VALUE "DE".
          05 C PIC 9(2) VALUE 42.
             88 C-OK VALUE 42.
       66 AB RENAMES A THRU B.
       01 D JUSTIFIED RIGHT PIC X(5).
       01 E REDEFINES D PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY AB
           IF C-OK
              DISPLAY "OK"
           ELSE
              DISPLAY "NO"
           END-IF
           MOVE "XY" TO D
           DISPLAY "[" E "]"
           STOP RUN.
