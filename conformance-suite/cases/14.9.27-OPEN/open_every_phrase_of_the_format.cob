      *>--- conformance-case
      *> id: open_every_phrase_of_the_format
      *> rules: [FMT-14.9.27.2]
      *> accept: {from: 2023}
      *> requires: [A.3-30, A.3-32, A.3-33, A.3-34, A.3-35, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.2, the general format of the OPEN statement.
      *> One statement opens files in the four modes, one group for
      *> each: INPUT, I-O, EXTEND and OUTPUT. The first three groups
      *> carry the three sharing phrases and the three retry phrases
      *> (§2023:14.7.9), the fourth has neither, one group names two
      *> files, and NO REWIND stands after a file of the INPUT and of
      *> the OUTPUT group. Each file is then used in the mode of its
      *> group, and the files are read back.
      *> A NO REWIND phrase for a file on mass storage gives status 07
      *> and not 00 (§2023:9.1.13.2), so the program shows the first
      *> digit of each status, 0 for a successful OPEN.
      *> Fails if a phrase or its place is refused, or if a file is
      *> opened in the mode of another group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "opnfmt1.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "opnfmt2.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S2.
           SELECT F3 ASSIGN TO "opnfmt3.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S3.
           SELECT F4 ASSIGN TO "opnfmt4.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S4.
           SELECT F5 ASSIGN TO "opnfmt5.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS S5.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       FD F3.
       01 R3 PIC X(3).
       FD F4.
       01 R4 PIC X(3).
       FD F5.
       01 R5 PIC X(3).
       WORKING-STORAGE SECTION.
       01 STATS.
          05 S1 PIC XX.
          05 S2 PIC XX.
          05 S3 PIC XX.
          05 S4 PIC XX.
          05 S5 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3
           MOVE "ONE" TO R1
           WRITE R1
           MOVE "TWO" TO R2
           WRITE R2
           MOVE "SIX" TO R3
           WRITE R3
           CLOSE F1 F2 F3
           OPEN INPUT SHARING WITH ALL OTHER RETRY 1 TIMES
                    F1 WITH NO REWIND
                I-O SHARING WITH NO OTHER RETRY FOR 1 SECONDS
                    F2
                EXTEND SHARING WITH READ ONLY RETRY FOREVER
                    F3
                OUTPUT F4 F5 WITH NO REWIND
           DISPLAY "OPENED " S1(1:1) S2(1:1) S3(1:1) S4(1:1) S5(1:1)
           READ F1
           DISPLAY "F1 " R1
           READ F2
           MOVE "2ND" TO R2
           REWRITE R2
           MOVE "TEN" TO R3
           WRITE R3
           MOVE "FOR" TO R4
           WRITE R4
           MOVE "FIV" TO R5
           WRITE R5
           DISPLAY "USED " S1(1:1) S2(1:1) S3(1:1) S4(1:1) S5(1:1)
           CLOSE F1 F2 F3 F4 F5
           OPEN INPUT F2 F3 F4 F5
           READ F2
           READ F3
           DISPLAY "F2 " R2 " F3 " R3
           READ F3
           READ F4
           READ F5
           DISPLAY "F3 " R3 " F4 " R4 " F5 " R5
           CLOSE F2 F3 F4 F5
           STOP RUN.
