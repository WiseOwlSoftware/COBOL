      *>--- conformance-case
      *> id: pb5685_cancel_report_close_resume
      *> rules: [GR-14.9.5.4-9]
      *> accept: [2002, 2023]
      *> requires: [A.4.7, A.4.11, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5685 (review R1-1) - §2023:14.9.5.4 GR9 (§2002:14.8.5.3 GR9):
      *> during execution of a CANCEL statement an implicit CLOSE is executed
      *> for each open file of the cancelled program. §2023:14.9.6.4 GR5: "the
      *> CLOSE statement for that file is completed and the
      *> EC-REPORT-NOT-TERMINATED exception condition is set to exist" when a
      *> report of the file is active. The implicit CLOSE is the CANCEL
      *> statement's, so the CANCEL's checking governs it
      *> (kb/Work/PB5685/2026-11-22-checking-state-of-the-cancels-implicit-close.md).
      *> As the declarative case (two active report files, checking enabled,
      *> USE AFTER EXCEPTION CONDITION EC-REPORT-NOT-TERMINATED), but the
      *> declarative ends with RESUME NEXT STATEMENT. The condition is the
      *> CANCEL statement's, so §2023:14.9.33.4 GR2a puts the implicit
      *> CONTINUE "immediately follows the end of the statement that was
      *> executing when control was transferred to the exception processing
      *> procedure": the CANCEL is left after the first condition, the second
      *> is never raised, and the statement after the CANCEL runs. Both files
      *> are closed before either condition is raised (the decision note), so
      *> the cancel itself is complete.
      *> EXPECTED (derived): S=0000, ES0 blank, DECL 1 once, AFTER-CANCEL,
      *> ES1=EC-REPORT-NOT-TERMINATED, M1=00 HELLO.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568RM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "pb5685res.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS MS1.
       DATA DIVISION.
       FILE SECTION.
       FD M1.
       01 MR1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 MS1 PIC XX.
       01 ES  PIC X(31).
       01 DN  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-NOT-TERMINATED.
       D1P.
           ADD 1 TO DN
           DISPLAY "DECL " DN " " FUNCTION EXCEPTION-STATUS
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "PB568RS"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "PB568RS"
           DISPLAY "AFTER-CANCEL"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568RS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5685res.rpt" FILE STATUS RS.
           SELECT RPT2 ASSIGN TO "pb5685res.rpt2" FILE STATUS RS2.
           SELECT F1 ASSIGN TO "pb5685res.dat"
               ORGANIZATION SEQUENTIAL SHARING WITH NO OTHER
               FILE STATUS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       FD RPT2 REPORT IS R-2.
       FD F1.
       01 R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 RS  PIC XX.
       01 RS2 PIC XX.
       01 FS1 PIC XX.
       01 SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS SRC.
       RD R-2
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS SRC.
       PROCEDURE DIVISION.
       S1.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           OPEN OUTPUT RPT2
           INITIATE R-2
           GENERATE DET-B
           OPEN OUTPUT F1
           MOVE "HELLO" TO R1
           WRITE R1
           DISPLAY "S=" RS FS1
           GOBACK.
       END PROGRAM PB568RS.
       END PROGRAM PB568RM.
