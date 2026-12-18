      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_7
      *> rules: [2002-GR-9.1.12-T1.7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 7 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOIMP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IOIMPF.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           DISPLAY FS
           MOVE "ABCD" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE SPACES TO R
           READ F
           DISPLAY FS
           DISPLAY R
           CLOSE F
           IF FS(1:1) NOT = "9"
              AND FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NO EC-I-O-IMP"
           ELSE
              DISPLAY "EXCEPTION"
           END-IF
           STOP RUN.
