      *>--- conformance-case
      *> id: SR-13_18_57_3-8
      *> rules: [SR-13.18.57.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR8 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Fails if TYPE is refused at level 01 of the file section, or
      *> the record has another layout.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "TYPEFS.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC TYPE REC-T.
       WORKING-STORAGE SECTION.
       01  REC-T TYPEDEF.
           05  R-NAME PIC X(5).
           05  R-NUM  PIC 9(3).
       01  R-NUM-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO R-NAME OF F1-REC
           MOVE 42 TO R-NUM OF F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY R-NAME OF F1-REC
           MOVE R-NUM OF F1-REC TO R-NUM-E1
           DISPLAY R-NUM-E1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
