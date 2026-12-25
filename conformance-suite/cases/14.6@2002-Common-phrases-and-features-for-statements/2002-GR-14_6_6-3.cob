      *>--- conformance-case
      *> id: 2002-GR-14_6_6-3
      *> rules: [2002-GR-14.6.6-3, 2014-GR-14.7.6-3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.6 GR3 and §2014:14.7.6 GR3: under standard
      *> arithmetic the rounding follows the ROUNDED phrase of the
      *> statement and the rules for standard intermediate data items.
      *> The sum 0.008 is rounded to 0.01 with ROUNDED and truncated to
      *> 0.00 without it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = 0.004 + 0.004
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 0.004 + 0.004
           MOVE R TO E
           DISPLAY E
           STOP RUN.
