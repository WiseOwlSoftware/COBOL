      *>--- conformance-case
      *> id: subscript-all-outside-a-function-argument
      *> rules: [1985-SR-IV.4.3.8.2.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: subscript-all-outside-a-function-argument-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 E PIC X OCCURS 3 VALUE "A".
       01 N PIC 9V9 VALUE 1.
       01 M PIC 9 VALUE 1.
       01 X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE E (ALL) TO X
           DISPLAY "OK".
           STOP RUN.
