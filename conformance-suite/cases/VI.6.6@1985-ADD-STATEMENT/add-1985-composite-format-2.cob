      *>--- conformance-case
      *> id: add-1985-composite-format-2
      *> rules: [1985-SR-VI.6.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: add-1985-composite-format-2-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR3: the composite of operands shall not contain
      *> more than 18 digits. Format 2, the items after GIVING excluded:
      *> A has 10 integer digits and B 9 decimal places. The control
      *> writes 8. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(10) VALUE 1.
       01 B PIC V9(9) VALUE 0.
       01 C PIC 9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD A B GIVING C
           DISPLAY "DONE"
           STOP RUN.
