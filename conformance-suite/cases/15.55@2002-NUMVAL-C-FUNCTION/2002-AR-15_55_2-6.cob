      *>--- conformance-case
      *> id: 2002-AR-15_55_2-6
      *> rules: [2002-AR-15.55.2-6, 2014-AR-15.63.2-6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:15.55.2 AR6 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Rule
      *> 7: argument-1 'shall contain at least one digit and may contain
      *> leading or trailing spaces'; the program DISPLAYs unedited
      *> numeric items, which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG-1     PIC X(8) VALUE "  123   ".
       01  ARG-2     PIC X(6) VALUE "0045  ".
       01  ED-1      PIC ZZ9.
       01  ED-2      PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE ED-1 = FUNCTION NUMVAL-C (ARG-1 LOCALE)
           COMPUTE ED-2 = FUNCTION NUMVAL-C (ARG-2 LOCALE) + 1
           DISPLAY ED-1
           DISPLAY ED-2
           STOP RUN.
