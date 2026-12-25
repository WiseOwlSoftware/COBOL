      *>--- conformance-case
      *> id: bit-group-value-figurative-space-control
      *> rules: [SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of bit-group-value-figurative-space: the same
      *> program without the violation. ZEROS may be moved to a boolean
      *> item and sets both boolean positions to 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGRPZER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G GROUP-USAGE BIT VALUE ZEROS.
          05 A PIC 1(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = B"00" DISPLAY "ZERO" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
