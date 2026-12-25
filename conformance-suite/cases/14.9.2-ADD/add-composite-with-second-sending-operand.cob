      *>--- conformance-case
      *> id: add-composite-with-second-sending-operand
      *> rules: [2002-SR-14.8.2.2-1, 2014-SR-14.9.2.2-1, SR-14.9.2.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: add-composite-with-second-sending-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 SR1 a) (§2014:14.9.2.2 SR1, §2002:14.8.2.2
      *> SR1): in format 1 the composite of operands is determined "by
      *> using all of the operands in the statement". It "shall not
      *> contain more than 31 digits" (§2023:14.7.7 SR2, §2014:14.7.6,
      *> §2002:14.6.6). A, the second sending operand, has 20 integer
      *> digits and the receiving operand 12 decimal digits: 32 digits.
      *> C, the first, has 9 digits. The program that has the statement
      *> is not called. Fails if only the first sending operand enters
      *> the composite.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACSSDM.
       PROCEDURE DIVISION.
           DISPLAY "RUNS"
           GOBACK.
       END PROGRAM ACSSDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACSSDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(20) VALUE 1.
       01 B PIC V9(12) VALUE .5.
       01 B2 PIC V9(11) VALUE .5.
       01 C PIC 9(9) VALUE 1.
       PROCEDURE DIVISION.
       P1.
<<         ADD C A TO B ON SIZE ERROR CONTINUE END-ADD.
           GOBACK.
       END PROGRAM ACSSDS.
