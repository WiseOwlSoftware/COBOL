      *>--- conformance-case
      *> id: add-1985-composite-format-1-second-sender
      *> rules: [1985-SR-VI.6.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: add-1985-composite-format-1-lists-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR3: "The composite of operands must not
      *> contain more than 18 digits"; SR3a: "In format 1 the
      *> composite of operands is determined by using all of the
      *> operands in a given statement."
      *> The second operand before TO, B, has 10 integer digits and
      *> the receiver T 9 decimal places: 19 digits. The first
      *> operand, A, and T have 18. Fails if the marked line is
      *> accepted in silence, as by a compiler that measures the first
      *> operand before TO only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP1S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(9) VALUE 1.
       01 B PIC 9(10) VALUE 2.
       01 S PIC 9(9) VALUE 3.
       01 C PIC 9(9) VALUE 4.
       01 T PIC V9(9) VALUE .5.
       01 U PIC V9(8) VALUE .5.
       01 CE PIC Z9.
       01 SE PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD A B TO T.
           ADD B TO C U.
           MOVE C TO CE.
           MOVE S TO SE.
           DISPLAY CE " " SE.
           STOP RUN.
