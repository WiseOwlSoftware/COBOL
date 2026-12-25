      *>--- conformance-case
      *> id: add-composite-with-second-receiving-operand-ok
      *> rules: [2002-SR-14.8.2.2-1, 2014-SR-14.9.2.2-1, SR-14.9.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of add-composite-with-second-receiving-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACRSDM.
       PROCEDURE DIVISION.
           DISPLAY "RUNS"
           GOBACK.
       END PROGRAM ACRSDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACRSDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(20) VALUE 1.
       01 B PIC V9(12) VALUE .5.
       01 B2 PIC V9(11) VALUE .5.
       01 C PIC 9(9) VALUE 1.
       PROCEDURE DIVISION.
       P1.
           ADD A TO C B2 ON SIZE ERROR CONTINUE END-ADD.
           GOBACK.
       END PROGRAM ACRSDS.
