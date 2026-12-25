      *>--- conformance-case
      *> id: first-entry-that-starts-in-area-a-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> flag: {kind: syntax, at: [85]}
      *> control: first-entry-that-starts-in-area-a-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.3.3 p3: "The first sentence or entry in a paragraph
      *> begins either on the same line as the paragraph header or
      *> paragraph-name or in area B of the next nonblank line that is
      *> not a comment line." The first entry of the FILE-CONTROL
      *> paragraph, the marked line, begins in area A. Fails if only a
      *> later sentence is held to area B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FENTA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<     SELECT F-1 ASSIGN TO "fentaf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F-1.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FIRST ENTRY".
           STOP RUN.
