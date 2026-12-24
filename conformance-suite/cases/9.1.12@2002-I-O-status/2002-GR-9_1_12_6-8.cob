      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-8
      *> rules: [2002-GR-9.1.12.6-8, 2014-GR-9.1.12.6-8]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.4.12]
      *> source-format: fixed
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
      *> GR8a: sequential access, the file open INPUT and then I-O.
      *> GR8b: dynamic and random access, the file open INPUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ST48.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ST48DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT F2 ASSIGN TO "ST48REL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-ST.
           SELECT F3 ASSIGN TO "ST48REL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       FD  F2.
       01  F2-REC PIC X(4).
       FD  F3.
       01  F3-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-ST   PIC XX.
       01  WS-DECL PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1 F2 F3.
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
           OPEN I-O F1
           WRITE F1-REC
           DISPLAY "WRITE I-O " WS-ST
           CLOSE F1
           OPEN OUTPUT F2
           MOVE 1 TO WS-KEY
           MOVE "AAAA" TO F2-REC
           WRITE F2-REC
           DISPLAY "DYNAMIC OUTPUT " WS-ST
           CLOSE F2
           OPEN INPUT F2
           MOVE 2 TO WS-KEY
           MOVE "BBBB" TO F2-REC
           WRITE F2-REC
           DISPLAY "DYNAMIC INPUT " WS-ST
           CLOSE F2
           OPEN INPUT F3
           MOVE "CCCC" TO F3-REC
           WRITE F3-REC
           DISPLAY "RANDOM INPUT " WS-ST
           CLOSE F3
           STOP RUN.
