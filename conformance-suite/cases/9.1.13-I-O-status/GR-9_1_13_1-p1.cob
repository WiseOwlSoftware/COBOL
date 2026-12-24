      *>--- conformance-case
      *> id: GR-9_1_13_1-p1
      *> rules: [GR-9.1.13.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32, A.3-35, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.13.1 (I-O status). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-06 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ios.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS K
               LOCK MODE IS MANUAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       01 FS PIC XX.
       PROCEDURE DIVISION.
           MOVE "??" TO FS
           OPEN OUTPUT F DISPLAY "OPEN " FS " " FUNCTION TRIM(
               FUNCTION EXCEPTION-FILE)
           MOVE 1 TO K
           MOVE "??" TO FS
           WRITE R FROM "AAAA"
               NOT INVALID KEY DISPLAY "IN-WRITE " FS
           END-WRITE
           MOVE "??" TO FS
           CLOSE F DISPLAY "CLOSE " FS
           OPEN I-O F
           MOVE "??" TO FS
           READ F RECORD
               INVALID KEY DISPLAY "IK " FS
               NOT INVALID KEY DISPLAY "IN-READ " FS
           END-READ
           MOVE "??" TO FS
           REWRITE R
               NOT INVALID KEY DISPLAY "IN-REWRITE " FS
           END-REWRITE
           MOVE "??" TO FS
           START F KEY IS EQUAL TO K
               NOT INVALID KEY DISPLAY "IN-START " FS
           END-START
           MOVE "??" TO FS
           UNLOCK F
           DISPLAY "UNLOCK " FS
           MOVE "??" TO FS
           DELETE F RECORD
               NOT INVALID KEY DISPLAY "IN-DELETE " FS
           END-DELETE
           MOVE "??" TO FS
           DELETE F RECORD
               INVALID KEY DISPLAY "IK-DELETE " FS " " FUNCTION TRIM(
                   FUNCTION EXCEPTION-FILE)
           END-DELETE
           CLOSE F
           MOVE "??" TO FS
           DELETE FILE F
           DISPLAY "DELETE-FILE " FS
           STOP RUN.
