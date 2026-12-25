      *>--- conformance-case
      *> id: file-description-entry-without-its-period-85
      *> rules: [1985-SR-IV.7.4-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: file-description-entry-without-its-period-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.4 p1: of the clauses of a Data Division entry, "The
      *> last clause is always terminated by a separator period." No
      *> period ends the entry of the file F. The level-number after
      *> it, the marked line, stands where the period is due.
      *> Fails if the period of an entry that begins with a level
      *> indicator may be left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDNOPER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdnoper.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD CONTAINS 4 CHARACTERS
<<     01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PERIOD".
           STOP RUN.
