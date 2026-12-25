      *>--- conformance-case
      *> id: table-element-named-without-a-subscript
      *> rules: [1985-SR-IV.4.3.8.2.3-4, 1985-SR-IV.4.3.8.5.1-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: table-element-named-without-a-subscript-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 E PIC X OCCURS 3 VALUE "A".
       01 X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE E TO X
           DISPLAY "OK".
           STOP RUN.
