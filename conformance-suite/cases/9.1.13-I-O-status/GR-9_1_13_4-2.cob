      *>--- conformance-case
      *> id: GR-9_1_13_4-2
      *> rules: [GR-9.1.13.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.13.4 GR2 (I-O status). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELST14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN TO "RELST14.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST1.
           SELECT IN-F ASSIGN TO "RELST14.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-REC PIC X(4).
       FD IN-F.
       01 IN-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-ST1 PIC XX.
       01 WS-ST2 PIC XX.
       01 WS-KEY PIC 9.
       01 WS-N PIC 99.
       01  WS-KEY-E PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-F
           PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 10
               MOVE "R0" TO OUT-REC(1:2)
               MOVE WS-N TO OUT-REC(3:2)
               WRITE OUT-REC
           END-PERFORM
           CLOSE OUT-F
           OPEN INPUT IN-F
           PERFORM 9 TIMES
               READ IN-F
                   AT END CONTINUE
               END-READ
           END-PERFORM
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-ST2 " " WS-KEY-E " " IN-REC
           READ IN-F
               AT END CONTINUE
           END-READ
           DISPLAY WS-ST2
           CLOSE IN-F
           STOP RUN.
