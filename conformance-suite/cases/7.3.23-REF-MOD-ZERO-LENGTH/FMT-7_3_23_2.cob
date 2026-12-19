      *>--- conformance-case
      *> id: FMT-7_3_23_2
      *> rules: [FMT-7.3.23.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.23.2 (REF-MOD-ZERO-LENGTH directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>REF-MOD-ZERO-LENGTH
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X   PIC X(5) VALUE "ABCDE".
       01 WS-N   PIC 9 VALUE 0.
       01 WS-P   PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" WS-X(WS-P:WS-N) "]"
           MOVE 3 TO WS-N
           DISPLAY "[" WS-X(WS-P:WS-N) "]"
           MOVE 0 TO WS-N
           DISPLAY "<" WS-X(1:WS-N) WS-X(5:1) ">"
           STOP RUN.
