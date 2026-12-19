      *>--- conformance-case
      *> id: FMT-13_2_1
      *> rules: [FMT-13.2.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.2.1 (Data division structure). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDSTRUCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIMIT CONSTANT AS 3.
       77 WS-COUNT PIC 9 VALUE 0.
       01 WS-REC.
          05 WS-NAME PIC X(5) VALUE "ALPHA".
          05 WS-NUM  PIC 99 VALUE 42.
       01  WS-COUNT-E PIC X.
       01  WS-NUM-E PIC Z9.
       LOCAL-STORAGE SECTION.
       01 LS-CONST CONSTANT AS "LS".
       77 LS-ITEM PIC X(4) VALUE "LOCL".
       01 LS-REC.
          05 LS-A PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           MOVE WS-LIMIT TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NAME WS-NUM-E
           DISPLAY LS-CONST LS-ITEM
           DISPLAY LS-REC
           STOP RUN.
