      *>--- conformance-case
      *> id: pb5685_cancel_report_close_callee_checking
      *> rules: [GR-14.9.5.4-9]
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
      *> The TURN directive stands between the caller and the callee, so by
      *> §2023:7.3.25.4 GR6 ("checking ... is enabled for the procedure
      *> division statements and procedure division headers that follow in the
      *> compilation group") only the callee's statements check the condition.
      *> The CANCEL is the caller's statement, not enabled: no condition exists
      *> though R-1 is active at the CANCEL.
      *> EXPECTED (derived): S=0000, ES0 and ES1 blank, AFTER-CANCEL, M1=00
      *> HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568CM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "pb5685cal.dat"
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
           CALL "PB568CS"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "PB568CS"
           DISPLAY "AFTER-CANCEL"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568CS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5685cal.rpt" FILE STATUS RS.
           SELECT F1 ASSIGN TO "pb5685cal.dat"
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
           OPEN OUTPUT F1
           MOVE "HELLO" TO R1
           WRITE R1
           DISPLAY "S=" RS FS1
           GOBACK.
       END PROGRAM PB568CS.
       END PROGRAM PB568CM.
