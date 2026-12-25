      *>--- conformance-case
      *> id: abnormal_termination_after_declarative
      *> rules: [GR-14.6.12-p1, GR-14.6.12-p4, 2002-GR-14.5.11-p1,
      *>    2014-GR-14.6.11-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> output-file: {name: KEPT.DAT, expected: abnormal_termination_after_declarative.dat}
      *>---
      *> §2023:14.6.12: "If an exception condition that would cause an
      *> abnormal run unit termination occurs, any applicable exception
      *> processing procedures are processed and then the following
      *> takes place." "Then in all cases ... the runtime system
      *> attempts to perform the operations of normal termination",
      *> among them the implicit CLOSE of each open file (14.6.11 2)).
      *> RAISE raises a fatal condition while KEPT-FILE is open. Its
      *> declarative writes the second record and completes; the run
      *> unit then ends, and KEPT.DAT must hold both records.
      *> Fails if the declarative is not processed before the
      *> termination (no DECLARATIVE line and no second record), if the
      *> file is closed before it, if the file is not closed (a record
      *> is lost) or if the run unit goes on (NOT TERMINATED).
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABNKEPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEPT-FILE ASSIGN TO "KEPT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  KEPT-FILE.
       01  KEPT-REC  PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D1-P.
           DISPLAY "DECLARATIVE"
           MOVE "RECORD-2" TO KEPT-REC
           WRITE KEPT-REC.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT KEPT-FILE
           MOVE "RECORD-1" TO KEPT-REC
           WRITE KEPT-REC
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT TERMINATED"
           STOP RUN.
