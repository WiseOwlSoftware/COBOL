      *>--- conformance-case
      *> id: bit-group-value-figurative-space
      *> rules: [SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: bit-group-value-figurative-space-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR13: "If the VALUE clause is specified at the
      *> group level, literal-1 shall be of the same category as the
      *> group item or shall be a figurative constant that is permitted
      *> in a MOVE statement to a receiving item of that category"
      *> (§2014:13.18.63.2 SR12 and §2002:13.16.61.2 SR11 likewise).
      *> A bit group is of category boolean, and "Any figurative
      *> constant for which the associated character or characters are
      *> not boolean characters shall not be moved to a boolean data
      *> item" (§2023:14.9.25.3 SR7), so SPACES is not permitted. Fails
      *> if the program is accepted with no diagnostic at the marked
      *> entry, as by a compiler that takes every figurative constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGRPSPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G GROUP-USAGE BIT VALUE SPACES.
          05 A PIC 1(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = B"00" DISPLAY "ZERO" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
