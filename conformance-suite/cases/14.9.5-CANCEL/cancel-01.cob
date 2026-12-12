      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5241_cancel_main_program_active
      *> rules: [GR-14.9.5.4-5]
      *> accept: [2002, 2014, 2023]
      *> main: yes
      *>---
       >>TURN EC-PROGRAM-CANCEL-ACTIVE CHECKING ON
      *> 14.9.5.4 GR5: "The program to be canceled shall not be in the
      *> active state or contain a program in the active state" (the
      *> 2002 text, 14.8.5.3 GR5, the same). The run unit's main
      *> program is in the active state though no CALL entered it, so
      *> its own CANCEL raises EC-PROGRAM-CANCEL-ACTIVE and "the
      *> referenced program is not canceled" (kb/Work PB5241; at 1985
      *> the same CANCEL takes no action, X.5.3.4 GR8). The declarative
      *> takes the condition and RESUME continues. The EC= line fails
      *> if nothing was raised; the last line fails if the CANCEL
      *> canceled the main program's contained PB5241B (GR4) all the
      *> same (a count of 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5241A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 M PIC 9 VALUE 0.
       77 MX PIC X.
       77 EX PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-CANCEL-ACTIVE.
       ERR-PARA.
           MOVE FUNCTION EXCEPTION-STATUS TO EX
           DISPLAY "EC=" EX
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P0.
           ADD 1 TO M
           CALL "PB5241B"
           CANCEL "PB5241A"
           MOVE M TO MX
           DISPLAY "AFTER-SELF-CANCEL M=" MX
           CALL "PB5241B"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5241B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 C PIC 9 VALUE 0.
       77 CX PIC X.
       PROCEDURE DIVISION.
       S0.
           ADD 1 TO C
           MOVE C TO CX
           DISPLAY "SUB " CX
           GOBACK.
       END PROGRAM PB5241B.
       END PROGRAM PB5241A.
      *>--- test
      *> id: pb154_cancel_active
      *> rules: [GR-14.9.5.4-5, DOC-A.1-18]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> main: yes
      *>---
       >>TURN EC-PROGRAM-CANCEL-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB154CA.
      *> kb/Work PB154 - 14.9.5 GR5: CANCEL of an ACTIVE program raises
      *> the fatal EC-PROGRAM-CANCEL-ACTIVE and the program is NOT
      *> canceled - the self-cancel inside A is handled by A's USE
      *> declarative, RESUME continues, and A's state survives (the
      *> second call answers 2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "A154"
           CALL "A154"
           STOP RUN.
       END PROGRAM PB154CA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A154.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-CANCEL-ACTIVE.
       ERR-PARA.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS(1:25)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           ADD 1 TO N
           CANCEL "A154"
           DISPLAY "A=" N
           GOBACK.
       END PROGRAM A154.
      *>--- test
      *> id: pb5685-cancel-report-exception-names-at-85
      *> rules: [GR-14.9.5.4-9]
      *> portable: unverified
      *>---
      *> NEGATIVE (kb/Work PB5685). EC-REPORT-NOT-TERMINATED is an exception
      *> condition of the 2002 model (§2002:14.8.6.3 GR5); COBOL-85 has no
      *> exception conditions and no TURN directive, so the directive that
      *> enables the condition of the CANCEL's implicit CLOSE is refused there.
      *> The accepted form is pb5685_cancel_implicit_close_active_report_2023.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5685N.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb5685_cancel_implicit_close_active_report_2023
      *> rules: [GR-14.9.5.4-9]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5685 - §2002:14.8.5.3 GR9 (§2023:14.9.5.4 GR9): "During
      *> execution of a CANCEL statement, an implicit CLOSE statement without
      *> any optional phrases is executed for each file-name associated with an
      *> internal file connector that is open in the program referenced in the
      *> CANCEL statement". §2002:14.8.6.3 GR5 (§2023:14.9.6.4 GR5): "If any
      *> report is in the active state, the CLOSE statement for that file is
      *> completed and the EC-REPORT-NOT-TERMINATED exception condition is set
      *> to exist". The subprogram opens its report file RPT, INITIATEs and
      *> GENERATEs R-1 (the report is active) and returns without TERMINATE;
      *> its other file F1 is written. CANCEL "SUB" closes both files, so the
      *> condition exists after CANCEL, checking being enabled for the unit
      *> (a nonfatal condition: the run unit goes on). The CANCEL's close of
      *> F1 completes first, so the main program reads F1's record back.
      *> EXPECTED (derived): S=0000 (both statuses), ES0 blank (no condition
      *> after the CALL), ES1=EC-REPORT-NOT-TERMINATED after the CANCEL, and
      *> M1=00 HELLO.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5685M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "pb5685a.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS MS1.
       DATA DIVISION.
       FILE SECTION.
       FD M1.
       01 MR1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 MS1 PIC XX.
       01 ES  PIC X(31).
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB5685S"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "PB5685S"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5685S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5685r.rpt" FILE STATUS RS.
           SELECT F1 ASSIGN TO "pb5685a.dat"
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
       END PROGRAM PB5685S.
       END PROGRAM PB5685M.
      *>--- test
      *> id: pb5685_cancel_report_close_callee_checking
      *> rules: [GR-14.9.5.4-9]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> main: yes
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
      *>--- test
      *> id: pb5685_cancel_report_close_checking_off
      *> rules: [GR-14.9.5.4-9]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5685 (review R1-1) - §2023:14.9.5.4 GR9 (§2002:14.8.5.3 GR9):
      *> during execution of a CANCEL statement an implicit CLOSE is executed
      *> for each open file of the cancelled program. §2023:14.9.6.4 GR5: "the
      *> CLOSE statement for that file is completed and the
      *> EC-REPORT-NOT-TERMINATED exception condition is set to exist" when a
      *> report of the file is active. The implicit CLOSE is the CANCEL
      *> statement's, so the CANCEL's checking governs it
      *> (kb/Work/PB5685/2026-11-22-checking-state-of-the-cancels-implicit-close.md).
      *> No TURN directive anywhere: §2023:7.3.25.4 GR1 "The default TURN
      *> directive is '>>TURN EC-ALL CHECKING OFF'", and §2023:14.6.13.1.1
      *> "By default, checking is not enabled for any exception condition".
      *> The report R-1 is active at the CANCEL, the implicit CLOSE completes
      *> (F1's record is read back) and no condition exists.
      *> EXPECTED (derived): S=0000, ES0 and ES1 blank, AFTER-CANCEL, M1=00
      *> HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568OM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "pb5685che.dat"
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
           CALL "PB568OS"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "PB568OS"
           DISPLAY "AFTER-CANCEL"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568OS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5685che.rpt" FILE STATUS RS.
           SELECT F1 ASSIGN TO "pb5685che.dat"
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
       END PROGRAM PB568OS.
       END PROGRAM PB568OM.
      *>--- test
      *> id: pb5685_cancel_report_close_declarative
      *> rules: [GR-14.9.5.4-9]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5685 (review R1-1) - §2023:14.9.5.4 GR9 (§2002:14.8.5.3 GR9):
      *> during execution of a CANCEL statement an implicit CLOSE is executed
      *> for each open file of the cancelled program. §2023:14.9.6.4 GR5: "the
      *> CLOSE statement for that file is completed and the
      *> EC-REPORT-NOT-TERMINATED exception condition is set to exist" when a
      *> report of the file is active. The implicit CLOSE is the CANCEL
      *> statement's, so the CANCEL's checking governs it
      *> (kb/Work/PB5685/2026-11-22-checking-state-of-the-cancels-implicit-close.md).
      *> Checking is enabled for the CANCEL and its source element declares
      *> USE AFTER EXCEPTION CONDITION EC-REPORT-NOT-TERMINATED. The callee
      *> leaves two report files active (R-1 on RPT, R-2 on RPT2), so the
      *> CANCEL executes two implicit CLOSE statements each of which sets the
      *> condition (GR5): §2023:14.6.13.1.4 GR3 runs the declarative for each,
      *> and "If execution of the declarative completes normally, execution
      *> continues as specified in the rules for normal execution", so the
      *> CANCEL completes and the statement after it runs.
      *> EXPECTED (derived): S=0000, ES0 blank, DECL 1 and DECL 2 each with
      *> EC-REPORT-NOT-TERMINATED, AFTER-CANCEL, ES1=EC-REPORT-NOT-TERMINATED,
      *> M1=00 HELLO.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568DM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "pb5685dec.dat"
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
           DISPLAY "DECL " DN " " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "PB568DS"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "PB568DS"
           DISPLAY "AFTER-CANCEL"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB568DS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5685dec.rpt" FILE STATUS RS.
           SELECT RPT2 ASSIGN TO "pb5685dec.rpt2" FILE STATUS RS2.
           SELECT F1 ASSIGN TO "pb5685dec.dat"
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
       END PROGRAM PB568DS.
       END PROGRAM PB568DM.
      *>--- test
      *> id: pb5685_cancel_report_close_resume
      *> rules: [GR-14.9.5.4-9]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> main: yes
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
      *>--- test
      *> id: pb5685_cancel_report_close_terminated
      *> rules: [GR-14.9.5.4-9]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> main: yes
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
      *>--- test
      *> id: pb154-cancel-numeric
      *> rules: [SR-14.9.5.3-1]
      *> portable: unverified
      *>---
      *> ISO 14.9.5.3 SR1: identifier-1 shall be defined as an
      *> alphanumeric or national data item - the CALL twin's screen
      *> (PB132) that CANCEL never got: a numeric target compiled clean
      *> and the statement was a silent no-op (kb/Work PB154).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB154N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) COMP.
       PROCEDURE DIVISION.
       MAIN.
           CANCEL WS-NUM
           STOP RUN.
      *>--- test
      *> id: pb4509-cancel-own-name-85
      *> rules: [SR-14.9.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4509 - at COBOL-85 a CANCEL that names a program by
      *> a word that is no data item is refused, even when the word is
      *> the program's own name. 14.9.5.2's third operand alternative,
      *> program-prototype-name-1, is a 2002 introduction (ISO/IEC
      *> 1989:2002 8.4.5.7; the 2023 8.4.6.8), so at 85 the word is
      *> identifier-1, and 14.9.5.3 SR1 (cite.py --check 14.9.5.3 ->
      *> OK 1)): "Identifier-1 shall be defined as an alphanumeric or
      *> national data item". No data item CNS85 exists (8.4.2.1):
      *> COBOL1639 at 85. The compiler took the word as a program
      *> prototype at 85 and compiled the CANCEL clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNS85.
       PROCEDURE DIVISION.
       MAIN.
           CANCEL CNS85.
           STOP RUN.
      *>--- test
      *> id: pb5240-cancel-numeric-function
      *> rules: [SR-14.9.5.3-1]
      *>---
      *> ISO 14.9.5.3 SR1: "Identifier-1 shall be defined as an
      *> alphanumeric or national data item." A function-identifier is
      *> an identifier there (kb/Work PB5240), and FUNCTION LENGTH is a
      *> numeric function, so the CANCEL below is refused at every
      *> edition with COBOL1696, as a numeric data item is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5240N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(6) VALUE "CFSUB1".
       PROCEDURE DIVISION.
       P1.
           CANCEL FUNCTION LENGTH (N).
           STOP RUN.
