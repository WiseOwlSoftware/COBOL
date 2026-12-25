      *>--- conformance-case
      *> id: termination_executes_no_use_procedure
      *> rules: [GR-14.6.11-2, 2014-GR-14.6.10-1, 2002-GR-14.5.10-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.6.11 2): "An implicit CLOSE statement without any
      *> phrases is executed for each file that is in the open mode ...
      *> Any exception processing procedures associated with these
      *> files are not executed." The CLOSE of a report file whose
      *> report is active meets an exception: "the CLOSE statement for
      *> that file is completed and the EC-REPORT-NOT-TERMINATED
      *> exception condition is set to exist" (14.9.6.4 5)). The
      *> explicit CLOSE of RPT-A shows that the declarative is executed
      *> for it. RPT-B is open with an active report when STOP RUN
      *> executes: its implicit CLOSE must not execute the declarative.
      *> The reading: a declarative whose USE statement names the
      *> condition, and not a file, is an exception processing
      *> procedure associated with the file for which the condition
      *> exists.
      *> Fails if the termination executes the declarative: USE
      *> EXECUTED then prints after STOPPING.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTSTOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-A ASSIGN TO "RPTA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RPT-B ASSIGN TO "RPTB.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-A REPORT IS RA.
       FD  RPT-B REPORT IS RB.
       REPORT SECTION.
       RD  RA PAGE LIMIT IS 20 LINES.
       01  DET-A TYPE IS DETAIL LINE IS PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "DET".
       RD  RB PAGE LIMIT IS 20 LINES.
       01  DET-B TYPE IS DETAIL LINE IS PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-NOT-TERMINATED.
       D1-P.
           DISPLAY "USE EXECUTED".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT-A RPT-B
           INITIATE RA RB
           GENERATE DET-A
           GENERATE DET-B
           DISPLAY "EXPLICIT CLOSE"
           CLOSE RPT-A
           DISPLAY "STOPPING"
           STOP RUN.
