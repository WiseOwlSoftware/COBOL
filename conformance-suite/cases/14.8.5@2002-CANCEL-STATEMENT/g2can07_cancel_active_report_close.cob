      *>--- conformance-case
      *> id: g2can07_cancel_active_report_close
      *> rules: [2002-GR-14.8.5.3-9, 2014-GR-14.9.5.3-9]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.3-40, 2014-A.4.6, 2014-A.4.10]
      *> source-format: fixed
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
       PROGRAM-ID. G2CNR7M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M1 ASSIGN TO "g2can07a.dat"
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
           CALL "G2CNR7S"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES0=" ES "|"
           CANCEL "G2CNR7S"
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ES1=" ES "|"
           OPEN INPUT M1
           READ M1
           DISPLAY "M1=" MS1 " " MR1
           CLOSE M1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNR7S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2can07r.rpt" FILE STATUS RS.
           SELECT F1 ASSIGN TO "g2can07a.dat"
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
       END PROGRAM G2CNR7S.
       END PROGRAM G2CNR7M.
