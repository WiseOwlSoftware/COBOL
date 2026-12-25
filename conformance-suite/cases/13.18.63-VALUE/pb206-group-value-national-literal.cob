      *>--- conformance-case
      *> id: pb206-group-value-national-literal
      *> rules: [SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11, SR-13.18.63.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb206-group-value-national-literal-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR13 (§2002:13.16.61.2 SR11 and
      *> §2014:13.18.63.2 SR12 say the same): "If the VALUE clause is
      *> specified at the group level, literal-1 shall be of the same
      *> category as the group item or shall be a figurative constant
      *> that is permitted in a MOVE statement to a receiving item of
      *> that category."
      *> GE is an alphanumeric group item and the literal is national.
      *> Fails if any nonnumeric literal is accepted for a group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 GE VALUE N"AB".
          05 E2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
