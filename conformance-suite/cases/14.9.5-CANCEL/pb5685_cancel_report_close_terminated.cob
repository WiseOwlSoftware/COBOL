      *>--- conformance-case
      *> id: pb5685_cancel_report_close_terminated
      *> rules: [GR-14.9.5.4-9, GR-9.1.15-p7]
      *> accept: [2002, 2023]
      *> requires: [A.4.7, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB5685 (review R1-1) - §2023:14.9.5.4 GR9 (§2002:14.8.5.3 GR9):
      *> during execution of a CANCEL statement an implicit CLOSE is executed
      *> for each open file of the cancelled program. §2023:14.9.6.4 GR5: "the
      *> CLOSE statement for that file is completed and the
      *> EC-REPORT-NOT-TERMINATED exception condition is set to exist" when a
      *> report of the file is active. The implicit CLOSE is the CANCEL
      *> statement's, so the CANCEL's checking governs it
      *> (kb/Work/PB5685/2026-11-22-checking-state-of-the-cancels-implicit-close.md).
      *> The callee TERMINATEs R-1 before it returns: §2023:13.8.4 "A report
      *> is in the active state after the successful execution of an INITIATE
      *> statement referencing that report description entry and before the
      *> successful execution of a TERMINATE statement". R-1 is inactive at
      *> the CANCEL, so GR5 sets nothing although checking is enabled.
      *> EXPECTED (derived): S=0000, ES0 and ES1 blank, AFTER-CANCEL, M1=00
      *> HELLO.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568TM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "pb5685ter.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS MS1.
       DATA DIVISION.
       FILE SECTION.
       FD M1.
       01 MR1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 MS1 PIC XX.
       01 ES  PIC X(31).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB568TS"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "PB568TS"
           DISPLAY "AFTER-CANCEL"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568TS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5685ter.rpt" FILE STATUS RS.
           SELECT F1 ASSIGN TO "pb5685ter.dat"
               ORGANIZATION SEQUENTIAL SHARING WITH NO OTHER
               FILE STATUS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       FD F1.
       01 R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 RS  PIC XX.
       01 FS1 PIC XX.
       01 SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS SRC.
       PROCEDURE DIVISION.
       S1.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           OPEN OUTPUT F1
           MOVE "HELLO" TO R1
           WRITE R1
           DISPLAY "S=" RS FS1
           GOBACK.
       END PROGRAM PB568TS.
       END PROGRAM PB568TM.
