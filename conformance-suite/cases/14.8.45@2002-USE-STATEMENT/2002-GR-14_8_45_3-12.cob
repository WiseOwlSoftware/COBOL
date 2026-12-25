      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-12
      *> rules: [2002-GR-14.8.45.3-12, 2014-GR-14.9.45.3-12,
      *>    2002-GR-14.8.45.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.45.3 GR12 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "USEIOTF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END.
       IO-ERR-PARA.
           MOVE "Y" TO WS-FLAG
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "REC1" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           READ TFILE
           DISPLAY "NEXT " WS-STAT " " WS-FLAG
           CLOSE TFILE
           STOP RUN.
