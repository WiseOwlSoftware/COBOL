      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-10
      *> rules: [2002-SR-13.16.33.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.2 SR10 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> multiple LINE clause '3 5 PLUS 2' prints at lines 3, 5 and
      *> 3+... no: 5+2=7, so LINE-COUNTER=7 (GR7, GR8, GR9), but DISPLAY
      *> WS-N shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-E PIC Z9.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 20 LINES.
       01  DTL TYPE IS DETAIL.
           05  LINE NUMBER IS 3 5 PLUS 2.
               10  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DTL
           MOVE LINE-COUNTER OF R1 TO WS-E
           DISPLAY WS-E
           TERMINATE R1
           CLOSE RPT-FILE
           STOP RUN.
