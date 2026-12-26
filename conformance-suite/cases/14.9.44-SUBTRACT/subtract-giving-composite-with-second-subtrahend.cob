      *>--- conformance-case
      *> id: subtract-giving-composite-with-second-subtrahend
      *> rules: [2002-SR-14.8.40.2-1, 2014-SR-14.9.40.2-1,
      *>    SR-14.9.44.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: subtract-composite-of-later-operands-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR1 b) (§2014:14.9.40.2 SR1, §2002:14.8.40.2
      *> SR1): in format 2 the composite of operands is determined by
      *> using all of the operands in the statement excluding the
      *> data items that follow the word GIVING. It "shall not
      *> contain more than 31 digits" (§2023:14.7.7 SR2,
      *> §2014:14.7.6, §2002:14.6.6). A, the operand after FROM, has
      *> 20 integer digits and B, the second operand before FROM, 12
      *> decimal digits: 32 digits. C, the first operand, has 9
      *> digits. The program that has the statement is not called.
      *> Fails if only the first operand before FROM and the one
      *> after it enter the composite.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCLOPM.
       PROCEDURE DIVISION.
           DISPLAY "RUNS"
           GOBACK.
       END PROGRAM SCLOPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCLOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(20) VALUE 1.
       01 B PIC V9(12) VALUE .5.
       01 B2 PIC V9(11) VALUE .5.
       01 C PIC 9(9) VALUE 1.
       01 R PIC 9(9).
       PROCEDURE DIVISION.
       P1.
           SUBTRACT C A FROM B2 ON SIZE ERROR CONTINUE END-SUBTRACT.
           SUBTRACT A FROM C B2 ON SIZE ERROR CONTINUE END-SUBTRACT.
<<         SUBTRACT C B FROM A GIVING R.
           GOBACK.
       END PROGRAM SCLOPS.
