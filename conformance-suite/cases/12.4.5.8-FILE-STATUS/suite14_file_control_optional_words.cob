      *>--- conformance-case
      *> id: suite14_file_control_optional_words
      *> rules: [FMT-12.4.5.5.1, 2014-FMT-12.4.4.4.1,
      *>    2002-FMT-12.3.4.4.1, FMT-12.4.5.8.2, 2014-FMT-12.4.4.7.1,
      *>    2002-FMT-12.3.4.7.1, FMT-12.4.5.9.2, 2014-FMT-12.4.4.8.1,
      *>    2002-FMT-12.3.4.8.1, FMT-12.4.5.12.2, 2014-FMT-12.4.4.11.1,
      *>    2002-FMT-12.3.4.12.1, FMT-12.4.5.13.2, 2014-FMT-12.4.4.12.1,
      *>    2002-FMT-12.3.4.13.1, FMT-12.4.5.14.2, 2014-FMT-12.4.4.13.1,
      *>    2002-FMT-12.3.4.14.1, FMT-12.4.5.1, 2002-FMT-12.3.4.1,
      *>    2014-FMT-12.4.4.1, 2002-FMT-12.3.4.5.1, 2014-FMT-12.4.4.5.1,
      *>    FMT-12.4.5.6.2, FMT-12.4.5.10.2]
      *> accept: {from: 2002}
      *> requires: [A.3-40, A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.7.3 GR1: "None"
      *> The optional words FILE, KEY, IS, MODE, TO and WITH are left
      *> out: ASSIGN "SUITRELF", STATUS
      *> FS, RELATIVE RK, RECORD XK, RECORD SKEY SOURCE S2 with one
      *> data-name-2, ALTERNATE RECORD AKEY SOURCE S1 DUPLICATES, ACCESS
      *> DYNAMIC and LOCK MANUAL LOCK ON RECORD. XF has LOCK ON RECORDS
      *> without MULTIPLE, SF LOCK ON MULTIPLE RECORD. Each clause has
      *> its effect: the relative key selects the record, the record
      *> keys find theirs and the status item receives 23 and 00. The
      *> control of the cases that break one of the formats.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W76TZXU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN "SUITRELF"
               ORGANIZATION RELATIVE
               ACCESS DYNAMIC
               RELATIVE RK
               RESERVE 2 AREA
               LOCK MANUAL LOCK ON RECORD
               STATUS FS.
           SELECT XF ASSIGN TO "SUITIDXF"
               ORGANIZATION INDEXED
               ACCESS DYNAMIC
               RECORD XK
               LOCK MANUAL LOCK ON RECORDS
               STATUS FS.
           SELECT SF ASSIGN TO "SUITIDXS"
               ORGANIZATION INDEXED
               ACCESS DYNAMIC
               RECORD SKEY SOURCE S2
               ALTERNATE RECORD AKEY SOURCE S1 DUPLICATES
               LOCK AUTOMATIC LOCK ON MULTIPLE RECORD
               STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RR PIC X(5).
       FD XF.
       01 XR.
          05 XK PIC XX.
          05 XD PIC XX.
       FD SF.
       01 SR.
          05 S1 PIC XX.
          05 S2 PIC XX.
       WORKING-STORAGE SECTION.
       01 RK PIC 9.
       01 FS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE 3 TO RK
           MOVE "THREE" TO RR
           WRITE RR
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 1 TO RK
           READ RELF INVALID KEY DISPLAY "NO RECORD 1 " FS
           END-READ
           MOVE 3 TO RK
           READ RELF INVALID KEY DISPLAY "NO RECORD 3 " FS
           END-READ
           DISPLAY RR FS
           CLOSE RELF
           OPEN OUTPUT XF
           MOVE "AAZZ" TO XR
           WRITE XR
           MOVE "BBYY" TO XR
           WRITE XR
           CLOSE XF
           OPEN INPUT XF
           MOVE "BB" TO XK
           READ XF INVALID KEY DISPLAY "NO KEY BB " FS
           END-READ
           DISPLAY XR FS
           CLOSE XF
           OPEN OUTPUT SF
           MOVE "CCWW" TO SR
           WRITE SR
           MOVE "CCVV" TO SR
           WRITE SR
           MOVE "DDUU" TO SR
           WRITE SR
           CLOSE SF
           OPEN INPUT SF
           MOVE "WW" TO S2
           READ SF KEY IS SKEY INVALID KEY DISPLAY "NO KEY " FS
           END-READ
           DISPLAY SR FS
           MOVE "DD" TO S1
           READ SF KEY IS AKEY INVALID KEY DISPLAY "NO ALTERNATE " FS
           END-READ
           DISPLAY SR FS
           MOVE "CC" TO S1
           READ SF KEY IS AKEY INVALID KEY DISPLAY "NO ALTERNATE " FS
           END-READ
           DISPLAY SR
           CLOSE SF
           STOP RUN.
