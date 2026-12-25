      *>--- conformance-case
      *> id: files_closed_at_termination_when_a_close_fails
      *> rules: [GR-14.6.11-2, 2014-GR-14.6.10-1, 2002-GR-14.5.10-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> output-file: {name: TERMERR.DAT, expected: files_closed_at_termination_when_a_close_fails.dat}
      *>---
      *> §2023:14.6.11 2): "These implicit close statements shall be
      *> executed for all open files in the run unit, even when an
      *> error occurs during the execution of one or more of the CLOSE
      *> statements."
      *> §2023:14.9.6.4 GR5: "If any report is in the active state,
      *> the CLOSE statement for that file is completed and the
      *> EC-REPORT-NOT-TERMINATED exception condition is set to
      *> exist."
      *> The reports R-A and R-B are active when STOP RUN is executed,
      *> so the implicit CLOSE of A-FILE and of B-FILE is in error.
      *> KEPT-FILE is opened between them, so one of the two errors
      *> comes before its CLOSE whether the files are closed in the
      *> order they were opened in or in the reverse of it. Its two
      *> records must be in the file afterwards, and no USE procedure
      *> may display its line.
      *> Fails if a run unit stops closing its files at the first
      *> CLOSE that is in error, and the records are not written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A-FILE ASSIGN TO "TERMERA.RPT".
           SELECT KEPT-FILE ASSIGN TO "TERMERR.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B-FILE ASSIGN TO "TERMERB.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  A-FILE REPORT IS R-A.
       FD  KEPT-FILE.
       01  KEPT-REC  PIC X(8).
       FD  B-FILE REPORT IS R-B.
       REPORT SECTION.
       RD  R-A.
       01  DA TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "A".
       RD  R-B.
       01  DB TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON A-FILE.
       D1-P.
           DISPLAY "USE PROCEDURE OF A-FILE".
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON B-FILE.
       D2-P.
           DISPLAY "USE PROCEDURE OF B-FILE".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT A-FILE
           OPEN OUTPUT KEPT-FILE
           OPEN OUTPUT B-FILE
           INITIATE R-A R-B
           GENERATE DA
           GENERATE DB
           MOVE "RECORD-1" TO KEPT-REC
           WRITE KEPT-REC
           MOVE "RECORD-2" TO KEPT-REC
           WRITE KEPT-REC
           DISPLAY "STOPPING WITH ACTIVE REPORTS"
           STOP RUN.
