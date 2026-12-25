      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-11-legal
      *> rules: [2014-SR-13.18.40.2-11, SR-13.18.40.3-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR11 (PICTURE clause). 31 digit positions,
      *> the most the rule allows: the first of the 32 currency symbols
      *> of A is no digit position, each P of B is one. The value 5 is
      *> edited as $5 at the right of A. Fails if the first symbol of
      *> the floating string is counted too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3522.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC $(32).
       01  B PIC 9(20)P(11).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" FUNCTION TRIM(A) "]".
           STOP RUN.
