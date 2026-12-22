      *>--- conformance-case
      *> id: suite02-value-all-zeros-condition-name-control
      *> rules: [2002-SR-8.3.1.2.5.2-1, 2014-SR-8.3.1.2.5.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of suite02-value-all-zeros-condition-name-flagged:
      *> the program with the figurative constant ZEROS written without
      *> the ALL phrase. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3ALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G PIC 9(4).
           88  G-ZE VALUE ZEROS.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
