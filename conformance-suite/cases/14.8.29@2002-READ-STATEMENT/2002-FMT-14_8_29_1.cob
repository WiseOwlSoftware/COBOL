      *>--- conformance-case
      *> id: 2002-FMT-14_8_29_1
      *> rules: [2002-FMT-14.8.29.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.1 (READ statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. READT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "READT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS PIC X(5).
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "AAAAA" TO F-REC
           WRITE F-REC
           MOVE "BBBBB" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL EOF-SW = "Y"
               READ F NEXT RECORD INTO WS
                   AT END
                       MOVE "Y" TO EOF-SW
                       DISPLAY "END"
                   NOT AT END
                       DISPLAY WS
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
