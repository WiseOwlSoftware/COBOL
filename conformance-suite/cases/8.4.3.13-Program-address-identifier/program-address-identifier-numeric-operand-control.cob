      *>--- conformance-case
      *> id: program-address-identifier-numeric-operand-control
      *> rules: [2002-SR-8.4.2.12.2-1, SR-8.4.3.13.3-1,
      *>    2014-SR-8.4.2.13.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> program-address-identifier-numeric-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAIDNUM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 N PIC X(8) VALUE "NOSUCHPG".
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM N
           DISPLAY "OK"
           STOP RUN.
