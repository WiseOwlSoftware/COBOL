      *>--- conformance-case
      *> id: 2014-GR-14_9_10_3-2
      *> rules: [2014-GR-14.9.10.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.10.3 GR2 (DISPLAY statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51E1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CON-DEV
           SYSOUT IS OUT-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC X(2000).
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL "0123456789" TO BIG
           DISPLAY BIG UPON CON-DEV
           DISPLAY BIG UPON OUT-DEV
           STOP RUN.
