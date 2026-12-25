      *>--- conformance-case
      *> id: 2002-GR-9_1_12-p5-2
      *> rules: [2002-GR-9.1.12-p5, 2014-GR-9.1.12-p5,
      *>    2002-GR-14.8.45.3-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 p5 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2002:9.1.12 p5: status first digit 1 or 2 sets EC-I-O-AT-END
      *> or EC-I-O-INVALID-KEY to exist; with the AT END or INVALID KEY
      *> phrase on the statement no USE procedure runs; without the
      *> phrase the applicable USE procedure runs.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5USE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "gr912p5a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "gr912p5b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1 F2.
       D1-P.
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-AT-END"
               DISPLAY "USE EC-I-O-AT-END"
           ELSE
               IF FUNCTION EXCEPTION-STATUS = "EC-I-O-INVALID-KEY"
                   DISPLAY "USE EC-I-O-INVALID-KEY"
               ELSE
                   DISPLAY "USE OTHER"
               END-IF
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT F1
           MOVE "REC1" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           READ F1
               AT END
                   IF FUNCTION EXCEPTION-STATUS = "EC-I-O-AT-END"
                       DISPLAY "A EC-I-O-AT-END"
                   ELSE
                       DISPLAY "A OTHER"
                   END-IF
           END-READ
           CLOSE F1
           OPEN INPUT F1
           READ F1
           READ F1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE 1 TO RK
           MOVE "ONE " TO R2
           WRITE R2
           CLOSE F2
           OPEN INPUT F2
           MOVE 5 TO RK
           READ F2
               INVALID KEY
                   IF FUNCTION EXCEPTION-STATUS = "EC-I-O-INVALID-KEY"
                       DISPLAY "I EC-I-O-INVALID-KEY"
                   ELSE
                       DISPLAY "I OTHER"
                   END-IF
           END-READ
           CLOSE F2
           OPEN INPUT F2
           MOVE 5 TO RK
           READ F2
           CLOSE F2
           STOP RUN.
