      *>--- conformance-case
      *> id: rc09_decimal_comma_literals_and_deediting
      *> rules: [1985-GR-VI.4.5.4-12, 2002-GR-12.2.6.3-14,
      *>    2014-GR-12.3.6.3-14, GR-12.3.7.4-14, 2014-SR-13.18.40.2-10,
      *>    SR-13.18.40.3-13, 2014-GR-14.9.24.3-6,
      *>    1985-GR-VI.6.3.1.1.1-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR14 (§2002:12.2.6.3 GR14; §2014:12.3.6.3 GR14):
      *> "the functionality of the characters used to represent the
      *> decimal separator and the grouping separator are exchanged".
      *> §1985:VI.4.5.4 GR12 says it of comma and period. The comma is
      *> the decimal separator of a VALUE literal, a literal in
      *> arithmetic and a literal in a relation; in the picture of E it
      *> is the decimal separator and the period groups, for editing and
      *> de-editing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RC09DPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC S9(5)V99 VALUE -1234,56.
       01  E PIC ZZ.ZZ9,99CR.
       01  B PIC S9(5)V99 SIGN LEADING SEPARATE.
       01  T REDEFINES B PIC X(8).
       01  F PIC 9V9 VALUE ,5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A TO E.
           DISPLAY "[" E "]".
           MOVE E TO B.
           DISPLAY T.
           COMPUTE B = 1,5 + 2,25 + F.
           DISPLAY T.
           IF A < -1234,55 AND A > -1234,57
               DISPLAY "RELATION".
           STOP RUN.
