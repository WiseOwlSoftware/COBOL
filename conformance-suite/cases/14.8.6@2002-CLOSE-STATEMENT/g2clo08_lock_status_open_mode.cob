      *>--- conformance-case
      *> id: g2clo08_lock_status_open_mode
      *> rules: [2002-FMT-14.8.6.1, 2002-GR-14.8.6.3-3,
      *>    2002-GR-14.8.6.3-4, 2002-GR-14.8.6.3-8, 2014-GR-14.9.6.3-3,
      *>    2014-FMT-14.9.6.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-12, 2002-B.3-13, 2002-B.3-14, 2002-B.3-16, 2014-A.3-22, 2014-A.3-23, 2014-A.3-24, 2014-A.3-26]
      *> source-format: fixed
      *>---
      *> §2002:14.8.6.1 -- the 2002 general format, rendered from PDF
      *> page 450: CLOSE {file-name-1 [{REEL|UNIT} [FOR REMOVAL] |
      *> WITH {NO REWIND|LOCK}]}... ; WITH LOCK is the 2002 alternative
      *> later editions removed. The one CLOSE at MULTI writes all four
      *> alternatives in one statement (§2002:14.8.6.3 GR10: as if
      *> separate CLOSEs, in order). WITH and FOR are optional words
      *> (not underlined on p450), so the program also writes the forms
      *> without them: UNIT REMOVAL at MULTI, CLOSE S2 LOCK and
      *> CLOSE S3 NO REWIND at SECOND.
      *> §2002:14.8.6.3 GR3, table 15: which category a file is (non-unit,
      *>   unit, reel) is the implementor's, so the program shows only
      *>   what every category gives: each CLOSE is successful (status
      *>   class 0; 00 or 07 by category, §2002:9.1.12.1), and CLOSE
      *>   REEL FOR REMOVAL and CLOSE UNIT leave a sequential file open
      *>   (f): the later WRITE to S1 is 00 and S1 holds both records.
      *>   (d) CLOSE = c: 00, the OPEN I-O after it 00.
      *> §2002:14.8.6.3 GR4 -- each CLOSE updates the I-O status: every
      *>   status is set to XX before each CLOSE line, so an untouched
      *>   status prints X.
      *> §2002:14.8.6.3 GR8 -- after CLOSE UNIT / REEL FOR REMOVAL the
      *>   connector is still open: the next CLOSE succeeds. (A second
      *>   CLOSE of a closed connector, 42, and an OPEN after WITH LOCK,
      *>   38, are critical statuses, and what follows one is the
      *>   implementor's, so neither is shown.)
      *> REEL and UNIT depend on a reel or mass storage device
      *> (§2002:B.3 item 12; 2023 Annex A.3 item 28), hence A.3-28.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLO08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "g2c8s1.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST1.
           SELECT S2 ASSIGN TO "g2c8s2.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST2.
           SELECT S3 ASSIGN TO "g2c8s3.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST3.
           SELECT R1 ASSIGN TO "g2c8r1.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STR.
       DATA DIVISION.
       FILE SECTION.
       FD S1.
       01 S1-REC PIC X(4).
       FD S2.
       01 S2-REC PIC X(4).
       FD S3.
       01 S3-REC PIC X(4).
       FD R1.
       01 R1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       01 STR PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT R1
           MOVE "RRRR" TO R1-REC
           WRITE R1-REC
           MOVE "XX" TO STR
           CLOSE R1
           DISPLAY "R-CLOSE=" STR
           OPEN I-O R1
           DISPLAY "R-REOPEN=" STR
           OPEN OUTPUT S1 S2 S3
           MOVE "AAAA" TO S1-REC
           WRITE S1-REC
           MOVE "BBBB" TO S2-REC
           WRITE S2-REC
           MOVE "CCCC" TO S3-REC
           WRITE S3-REC
           MOVE "XX" TO ST1 ST2 ST3 STR
           CLOSE S1 REEL FOR REMOVAL S2 UNIT REMOVAL S3 WITH NO REWIND
                 R1 WITH LOCK
           DISPLAY "MULTI=" ST1(1:1) " " ST2(1:1) " " ST3(1:1) " "
                   STR(1:1)
           MOVE "DDDD" TO S1-REC
           WRITE S1-REC
           DISPLAY "S1-WRITE=" ST1
           OPEN INPUT S3
           MOVE "XX" TO ST1 ST2 ST3
           CLOSE S1
           CLOSE S2 LOCK
           CLOSE S3 NO REWIND
           DISPLAY "SECOND=" ST1(1:1) " " ST2(1:1) " " ST3(1:1)
           OPEN INPUT S1
           READ S1 AT END CONTINUE END-READ
           DISPLAY "S1-R1=" ST1 " " S1-REC
           READ S1 AT END CONTINUE END-READ
           DISPLAY "S1-R2=" ST1 " " S1-REC
           READ S1 AT END CONTINUE END-READ
           DISPLAY "S1-R3=" ST1
           MOVE "XX" TO ST1
           CLOSE S1
           DISPLAY "S1-CLOSE=" ST1
           STOP RUN.
