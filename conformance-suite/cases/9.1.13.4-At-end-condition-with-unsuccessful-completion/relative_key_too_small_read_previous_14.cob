      *>--- conformance-case
      *> id: relative_key_too_small_read_previous_14
      *> rules: [GR-9.1.13.4-2, 2014-GR-9.1.12.3-2,
      *>    2002-GR-9.1.12.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2023:9.1.13.4 GR2 (§2014:9.1.12.3 GR2, §2002:9.1.12.3 GR2):
      *> "I-O status = 14. A sequential READ statement is attempted for
      *> a relative file and the number of significant digits in the
      *> relative record number is larger than the size of the relative
      *> key data item described for the file." The file has the
      *> records 1 and 10, and the relative key of F has one digit.
      *> START LAST selects record 10, whose number has two digits:
      *> READ PREVIOUS gives 14 and the at end condition. START FIRST
      *> selects record 1, and READ PREVIOUS gives it. Fails if the
      *> digits are counted in a READ NEXT only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELPV14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT W ASSIGN TO "relpv14.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KW FILE STATUS IS ST.
           SELECT F ASSIGN TO "relpv14.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KF FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  W.
       01  W-REC PIC X(3).
       FD  F.
       01  F-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  KW PIC 99.
       01  KF PIC 9.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT W
           MOVE 1 TO KW
           MOVE "R01" TO W-REC
           WRITE W-REC
           MOVE 10 TO KW
           MOVE "R10" TO W-REC
           WRITE W-REC
           CLOSE W
           OPEN INPUT F
           START F FIRST
           DISPLAY "START FIRST " ST
           READ F PREVIOUS
               AT END DISPLAY "AT END " ST
               NOT AT END DISPLAY "RECORD " F-REC " " ST
           END-READ
           START F LAST
           DISPLAY "START LAST " ST
           READ F PREVIOUS
               AT END DISPLAY "AT END " ST
               NOT AT END DISPLAY "RECORD " F-REC " " ST
           END-READ
           CLOSE F
           STOP RUN.
