      *>--- conformance-case
      *> id: 2014-GR-8_3_1_2_5_3-5
      *> rules: [2014-GR-8.3.1.2.5.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.2.5.3 GR5 (Figurative constant values). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HVNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAL.
       SPECIAL-NAMES.
           ALPHABET NAL FOR NATIONAL IS NX"FFFF" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N.
       01 X PIC X.
       PROCEDURE DIVISION.
           MOVE HIGH-VALUE TO N
           IF N = NX"FFFE" DISPLAY "NAT-HV=FFFE"
           ELSE DISPLAY "NAT-HV=OTHER" END-IF
           MOVE HIGH-VALUE TO X
           IF X = X"FF" DISPLAY "AN-HV=NATIVE"
           ELSE DISPLAY "AN-HV=OTHER" END-IF
           STOP RUN.
