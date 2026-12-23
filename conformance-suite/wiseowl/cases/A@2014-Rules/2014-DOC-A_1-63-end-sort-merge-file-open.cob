      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-sort-merge-file-open
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SORT-MERGE-FILE-OPEN  status 41 of the implicit OPEN, no
      *>     FILE STATUS clause and no USE procedure.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d14a163t.in".
           SELECT F2 ASSIGN TO "d14a163t.out".
           SELECT SF ASSIGN TO "d14a163t.srt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       SD SF.
       01 SR PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           DISPLAY "BEFORE"
           SORT SF ON ASCENDING KEY SR USING F1 GIVING F2
           DISPLAY "NOT REACHED"
           STOP RUN.
