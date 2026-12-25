      *>--- conformance-case
      *> id: table-element-named-without-a-subscript-control
      *> rules: [1985-SR-IV.4.3.8.2.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> table-element-named-without-a-subscript:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSUB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 E PIC X OCCURS 3 VALUE "A".
       01 X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE E (1) TO X
           DISPLAY "OK".
           STOP RUN.
