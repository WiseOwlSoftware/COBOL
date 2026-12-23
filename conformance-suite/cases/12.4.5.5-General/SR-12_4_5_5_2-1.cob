      *>--- conformance-case
      *> id: SR-12_4_5_5_2-1
      *> rules: [SR-12.4.5.5.2-1, 2014-SR-12.4.4.4.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.5.2 SR1 (General). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SRTIN.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT OUT-FILE ASSIGN TO "SRTOUT.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT SORT-FILE ASSIGN TO "SRTWK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC PIC X(3).
       FD  OUT-FILE.
       01  OUT-REC PIC X(3).
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "CCC" TO IN-REC
           WRITE IN-REC
           MOVE "AAA" TO IN-REC
           WRITE IN-REC
           MOVE "BBB" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING IN-FILE
               GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
