      *>--- conformance-case
      *> id: 2002-AR-15_55_2-6
      *> rules: [2002-AR-15.55.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.2 AR6 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG-1     PIC X(8) VALUE "  123   ".
       01  ARG-2     PIC X(6) VALUE "0045  ".
       01  RES-1     PIC 9(3).
       01  RES-2     PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE RES-1 = FUNCTION NUMVAL-C (ARG-1 LOCALE)
           COMPUTE RES-2 = FUNCTION NUMVAL-C (ARG-2 LOCALE) + 1
           DISPLAY RES-1
           DISPLAY RES-2
           STOP RUN.
