      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-8
      *> rules: [2002-GR-9.1.12.6-8, 2014-GR-9.1.12.6-8]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR8 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ST48.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ST48DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST   PIC XX.
       01  WS-DECL PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       F1-ERR-P.
           MOVE "Y" TO WS-DECL.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO F1-REC
           WRITE F1-REC
           DISPLAY "WRITE OUTPUT " WS-ST
           CLOSE F1
           OPEN INPUT F1
           DISPLAY "OPEN INPUT " WS-ST
           MOVE "KLMNOPQRST" TO F1-REC
           WRITE F1-REC
           DISPLAY "WRITE INPUT " WS-ST
           DISPLAY "DECLARATIVE " WS-DECL
           CLOSE F1
           STOP RUN.
