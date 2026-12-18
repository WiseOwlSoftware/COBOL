      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-12
      *> rules: [2002-GR-14.8.10.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR12 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SCREEN-FIELD-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPOVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.
          05 LINE 1 COLUMN 3 PIC X(5) FROM WS-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OVL-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-FIELD-OVERLAP.
       OVL-PARA.
           DISPLAY "OVERLAP"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY SCR
           DISPLAY "NO OVERLAP"
           STOP RUN.
