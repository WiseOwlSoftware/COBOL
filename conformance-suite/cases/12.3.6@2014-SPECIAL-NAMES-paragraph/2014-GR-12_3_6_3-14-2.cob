      *>--- conformance-case
      *> id: 2014-GR-12_3_6_3-14-2
      *> rules: [2014-GR-12.3.6.3-14, 2002-GR-12.2.6.3-14,
      *>    GR-12.3.7.4-14]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The rule says which character a numeric literal is
      *>    written with, and the literal is in the source text"}
      *> control: decimal_point_is_comma_literal_control
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.3 GR14 a): "The character written in numeric
      *> literals to represent the decimal separator shall be the
      *> comma." The marked line writes a period, which the clause
      *> makes the grouping separator; the control writes a comma.
      *> Fails if both characters are taken for the decimal separator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021G14P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5)V99.
       01 E PIC Z(4)9,99.
       PROCEDURE DIVISION.
<<         MOVE 12.5 TO N
           MOVE N TO E
           DISPLAY E
           STOP RUN.
