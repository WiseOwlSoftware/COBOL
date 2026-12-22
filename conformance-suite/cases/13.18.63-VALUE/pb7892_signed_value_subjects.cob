      *>--- conformance-case
      *> id: pb7892_signed_value_subjects
      *> rules: [SR-13.18.63.3-3, 2002-SR-13.16.61.2-3,
      *>    2014-SR-13.18.63.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7892. The control of
      *> pb7892-signed-value-on-unsigned-condition: a signed numeric
      *> literal in formats 1, 2 and 3 for a signed numeric data item
      *> (§2023:13.18.63.3 SR3; the same subject at 2002 and 2014).
      *> DERIVATION: N is -5, which -9 THRU -1 contains; T (3) is +2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7892C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3) VALUE -5.
          88 NEG VALUE -9 THRU -1.
       01 G.
          05 T PIC S9 OCCURS 3 VALUE +2 FROM (1) TO (3).
       01 N-E PIC -ZZ9.
       01 T-E PIC +9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N TO N-E
           MOVE T (3) TO T-E
           DISPLAY "N=" N-E " T=" T-E
           IF NEG DISPLAY "NEG" END-IF
           STOP RUN.
