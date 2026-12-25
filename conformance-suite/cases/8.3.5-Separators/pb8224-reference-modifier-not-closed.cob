      *>--- conformance-case
      *> id: pb8224-reference-modifier-not-closed
      *> rules: [1985-SR-IV.4.2.1-4, 2002-SR-8.3.2-4, 2014-SR-8.3.2-4,
      *>    SR-8.3.5-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb8224-subscript-and-modifier-closed-control
      *> source-format: fixed
      *>---
      *> kb/Work PB8224. A reference modifier has no
      *> right parenthesis. "Except in pseudo-text, parentheses may
      *> appear only in balanced pairs of left and right parentheses"
      *> delimiting subscripts, a list of function arguments, a reference
      *> modifier, expressions or conditions (§1985:IV.4.2.1 SR4,
      *> §2002:8.3.2 SR4, §2014:8.3.2 SR4, §2023:8.3.5 SR4).
      *> Fails if the reader of the list ends it at the word TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8224F.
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
<<         MOVE X (1:2 TO S.
           DISPLAY S.
           STOP RUN.
