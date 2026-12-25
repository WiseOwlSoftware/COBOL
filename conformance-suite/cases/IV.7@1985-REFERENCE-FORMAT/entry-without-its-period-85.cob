      *>--- conformance-case
      *> id: entry-without-its-period-85
      *> rules: [1985-SR-IV.7.4-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: entry-without-its-period-85-control
      *>---
      *> §1985:IV.7.4 p1: of the clauses of a Data Division entry, "The
      *> last clause is always terminated by a separator period." On
      *> the marked line no period ends the entry of A, and the entry
      *> of B follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTNOPER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05 A PIC X VALUE "A" 05 B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
