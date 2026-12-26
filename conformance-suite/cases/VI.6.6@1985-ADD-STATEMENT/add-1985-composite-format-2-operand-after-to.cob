      *>--- conformance-case
      *> id: add-1985-composite-format-2-operand-after-to
      *> rules: [1985-SR-VI.6.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: add-1985-composite-format-2-operand-after-to-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR3 b.: "In format 2 the composite of
      *> operands is determined by using all of the operands in a
      *> given statement excluding the data items that follow the
      *> word GIVING." A, before TO, has 10 integer digits, and B,
      *> after TO, 9 decimal places: 19 digits. In the control B has
      *> 8, together 18. Fails if only the operands before TO are
      *> measured.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133ADDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(10) VALUE 1.
       01  B PIC V9(9) VALUE 0.
       01  C PIC 9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD A TO B GIVING C.
           IF C = 1 DISPLAY "ONE".
           STOP RUN.
