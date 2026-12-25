      *>--- conformance-case
      *> id: subtract-composite-of-later-operands-85-control
      *> rules: [1985-SR-VI.6.26.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR3: "The composite of operands must not
      *> contain more than 18 digits." The control of the two tests in
      *> which a later operand brings the composite over the limit: C
      *> has eight decimal places, and with the ten integer places of A
      *> it makes 18 digits. A is 0, so N stays 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 0.
       01  A PIC 9(10) VALUE 0.
       01  N PIC 9(4) VALUE 9.
       01  V PIC V9(9) VALUE 0.
       01  C PIC V9(8) VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT W A FROM C.
           SUBTRACT A FROM N C.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
