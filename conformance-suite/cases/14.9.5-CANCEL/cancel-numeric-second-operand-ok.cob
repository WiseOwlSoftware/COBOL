      *>--- conformance-case
      *> id: cancel-numeric-second-operand-ok
      *> rules: [2002-SR-14.8.5.2-1, 2014-SR-14.9.5.2-1, SR-14.9.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of cancel-numeric-second-operand: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KNSOM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(8) VALUE "KNSOX".
       01 QN PIC X(8) VALUE "KNSOY".
       01 NN PIC 9(8) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           CANCEL PN QN.
           DISPLAY "CANCEL".
           STOP RUN.
