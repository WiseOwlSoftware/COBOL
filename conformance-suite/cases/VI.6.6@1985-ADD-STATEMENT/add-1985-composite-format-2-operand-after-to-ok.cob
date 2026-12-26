      *>--- conformance-case
      *> id: add-1985-composite-format-2-operand-after-to-ok
      *> rules: [1985-SR-VI.6.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> add-1985-composite-format-2-operand-after-to: B has 8
      *> decimal places, and the composite 18 digits. C has 9 and 9:
      *> the item after GIVING is not measured.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133ADDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(10) VALUE 1.
       01  B PIC V9(8) VALUE 0.
       01  C PIC 9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A TO B GIVING C.
           IF C = 1 DISPLAY "ONE".
           STOP RUN.
