      *>--- conformance-case
      *> id: 2002-GR-8_5_1_1-p1
      *> rules: [2002-GR-8.5.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.1 p1 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHYSFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "PHYSDATA"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE
           BLOCK CONTAINS 2 RECORDS.
       01  DATA-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT DATA-FILE
           MOVE "FIRST" TO DATA-REC
           WRITE DATA-REC
           MOVE "SECOND" TO DATA-REC
           WRITE DATA-REC
           MOVE "THIRD" TO DATA-REC
           WRITE DATA-REC
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ DATA-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       DISPLAY "[" DATA-REC "]"
               END-READ
           END-PERFORM
           CLOSE DATA-FILE
           DISPLAY "COUNT " WS-COUNT
           STOP RUN.
