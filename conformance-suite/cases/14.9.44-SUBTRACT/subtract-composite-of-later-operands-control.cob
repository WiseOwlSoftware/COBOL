      *>--- conformance-case
      *> id: subtract-composite-of-later-operands-control
      *> rules: [2002-SR-14.8.40.2-1, 2014-SR-14.9.40.2-1,
      *>    SR-14.9.44.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of subtract-composite-with-second-subtrahend,
      *> subtract-composite-with-second-receiving-operand and
      *> subtract-giving-composite-with-second-subtrahend: each
      *> statement has B2, with 11 decimal digits, so each composite
      *> has 20 integer and 11 decimal digits, 31 in all.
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
           SUBTRACT C B2 FROM A GIVING R.
           GOBACK.
       END PROGRAM SCLOPS.
