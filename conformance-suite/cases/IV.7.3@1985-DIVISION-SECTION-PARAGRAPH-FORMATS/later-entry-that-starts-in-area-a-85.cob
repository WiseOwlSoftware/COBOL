      *>--- conformance-case
      *> id: later-entry-that-starts-in-area-a-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> flag: {kind: syntax, at: [85]}
      *> control: later-entry-that-starts-in-area-a-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.3.3 p3: "Successive sentences or entries either
      *> begin in area B of the same line as the preceding sentence or
      *> entry or in area B of the next nonblank line that is not a
      *> comment line." The second entry of the FILE-CONTROL paragraph,
      *> the marked line, begins in area A.
      *> Fails if only the first entry of a paragraph is held to area
      *> B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENTA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "sentaf1.dat".
<<     SELECT F-2 ASSIGN TO "sentaf2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F-1.
       01  F-REC PIC X(4).
       FD  F-2.
       01  G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "TWO ENTRIES".
           STOP RUN.
