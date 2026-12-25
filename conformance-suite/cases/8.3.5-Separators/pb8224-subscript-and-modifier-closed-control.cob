      *>--- conformance-case
      *> id: pb8224-subscript-and-modifier-closed-control
      *> rules: [1985-SR-IV.4.2.1-4, 2002-SR-8.3.2-4, 2014-SR-8.3.2-4,
      *>    SR-8.3.5-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb8224-subscript-not-closed and
      *> pb8224-reference-modifier-not-closed: the same program with the
      *> right parentheses. The first element of T is 7, the first two
      *> characters of X are 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8224G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "12.5".
       01 S PIC X(4).
       01 T.
          02 E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "742" TO T.
           MOVE E (1) TO S.
           DISPLAY S.
           MOVE X (1:2) TO S.
           DISPLAY S.
           STOP RUN.
