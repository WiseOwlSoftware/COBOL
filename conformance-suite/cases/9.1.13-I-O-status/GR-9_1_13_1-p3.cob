      *>--- conformance-case
      *> id: GR-9_1_13_1-p3
      *> rules: [GR-9.1.13.1-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.13.1 (I-O status). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-06 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FATALNOT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fatnot.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "fatnotg.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS K
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       FD G.
       01 RG PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 K PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
           READ F
               AT END DISPLAY "ATEND"
               NOT AT END DISPLAY "NOT-ATEND"
           END-READ
           DISPLAY "R " FS
           WRITE RG
               INVALID KEY DISPLAY "IK"
               NOT INVALID KEY DISPLAY "NOT-IK"
           END-WRITE
           DISPLAY "W " GS
           STOP RUN.
