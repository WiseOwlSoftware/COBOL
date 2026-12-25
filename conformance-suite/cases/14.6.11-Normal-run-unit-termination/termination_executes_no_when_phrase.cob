      *>--- conformance-case
      *> id: termination_executes_no_when_phrase
      *> rules: [GR-14.6.11-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.6.11 2): "Any exception processing procedures
      *> associated with these files are not executed." The implicit
      *> CLOSE of a report file whose report is active meets
      *> EC-REPORT-NOT-TERMINATED (§2023:14.9.6.4 5)). The WHEN phrase
      *> of the PERFORM statement around STOP RUN names the condition
      *> and enables checking for it, and is such a procedure: it is
      *> executed for the explicit CLOSE of RPT-A, and it must not be
      *> for the implicit CLOSE of RPT-B.
      *> Fails if the termination looks for a WHEN phrase: WHEN
      *> EXECUTED then prints after STOPPING.
      *> termination_executes_no_use_procedure shows the same for a USE
      *> procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTSTPW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-A ASSIGN TO "RPTWA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RPT-B ASSIGN TO "RPTWB.DAT"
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
       MAIN-P.
           OPEN OUTPUT RPT-A RPT-B
           INITIATE RA RB
           GENERATE DET-A
           GENERATE DET-B
           PERFORM
               DISPLAY "EXPLICIT CLOSE"
               CLOSE RPT-A
               DISPLAY "STOPPING"
               STOP RUN
           WHEN EC-REPORT-NOT-TERMINATED
               DISPLAY "WHEN EXECUTED"
           END-PERFORM
           DISPLAY "AFTER PERFORM"
           STOP RUN.
