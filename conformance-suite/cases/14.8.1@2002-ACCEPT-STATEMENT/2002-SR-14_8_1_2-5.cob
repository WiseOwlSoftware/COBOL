      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-5
      *> rules: [2002-SR-14.8.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.2 SR5 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN   PIC 9(2) VALUE 5.
       01 WS-COL   PIC 9(2) VALUE 10.
       01 WS-SUM   PIC 9(3) VALUE 0.
       01 WS-FLD   PIC X(5) VALUE "HELLO".
       01 WS-FLAG  PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-FLD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
              ACCEPT SCR AT LINE WS-LIN COLUMN WS-COL
           END-IF
           ADD WS-LIN WS-COL GIVING WS-SUM
           DISPLAY WS-LIN
           DISPLAY WS-COL
           DISPLAY WS-SUM
           DISPLAY WS-FLD
           STOP RUN.
