      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_27-2
      *> rules: [2002-GR-14.5.12.1.5-T14.27, 2014-GR-14.6.12.1.5-T14.37,
      *>    GR-14.6.13.1.6-T13.51]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 27 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-EOP-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPOVD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "EOPOVD.OUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           LINAGE IS 2 LINES.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-HIT  PIC X VALUE "N".
       01  WS-NAME PIC X(19) VALUE SPACES.
       01  WS-I    PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OVF-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP-OVERFLOW.
       OVF-PARA.
           MOVE "Y" TO WS-HIT
           MOVE FUNCTION EXCEPTION-STATUS TO WS-NAME.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
               MOVE "A LINE" TO PRT-REC
               WRITE PRT-REC AFTER ADVANCING 1 LINE
           END-PERFORM
           DISPLAY WS-HIT " " WS-NAME
           CLOSE PRT
           DISPLAY "CONTINUED"
           STOP RUN.
