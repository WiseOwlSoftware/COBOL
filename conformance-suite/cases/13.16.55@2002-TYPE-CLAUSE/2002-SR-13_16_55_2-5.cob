      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-5
      *> rules: [2002-SR-13.16.55.2-5, 2014-SR-13.18.57.2-5,
      *>    SR-13.18.57.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sign_of_a_type_below_plain_groups_control
      *> source-format: fixed
      *>---
      *> §2002:13.16.55.2 SR5 (TYPE clause). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1538 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-T TYPEDEF PIC 9(4).
       01 GRP USAGE DISPLAY.
<<        05 FLD TYPE NUM-T.
       PROCEDURE DIVISION.
           MOVE 12 TO FLD
           DISPLAY FLD
           STOP RUN.
