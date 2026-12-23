      *>--- conformance-case
      *> id: GR-9_1_4-p2
      *> rules: [GR-9.1.4-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.4 (Files). An output test: the program must translate
      *> and run at 2023 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> inventory-2023 new-06 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M ASSIGN TO "m.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD M.
       01 MR PIC X(4).
       PROCEDURE DIVISION.
           CALL "OUTERC"
           CALL "OUTERC"
           CANCEL "OUTERC"
           CALL "OUTERC"
           OPEN OUTPUT M
           MOVE "TERM" TO MR
           WRITE MR
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERC.
       PROCEDURE DIVISION.
           CALL "INNERC"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c.dat" ORGANIZATION IS SEQUENTIAL
              FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "IN " FS
           GOBACK.
       END PROGRAM INNERC.
       END PROGRAM OUTERC.
