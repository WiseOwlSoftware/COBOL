      *>--- conformance-case
      *> id: 2014-GR-12_3_6_3-10
      *> rules: [2014-GR-12.3.6.3-10, 2014-GR-8.3.1.2.5.3-6,
      *>    2014-GR-8.3.1.2.5.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.3 GR10 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS T FOR NATIONAL IS TN.
       SPECIAL-NAMES.
           ALPHABET T IS "B" "A"
           ALPHABET TN FOR NATIONAL IS N"Z" N"Y"
           CLASS L IS LOW-VALUE
           CLASS H IS HIGH-VALUE
           CLASS LN FOR NATIONAL IS LOW-VALUE
           CLASS HN FOR NATIONAL IS HIGH-VALUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 N PIC N.
       PROCEDURE DIVISION.
           MOVE X"00" TO X
           IF X IS L DISPLAY "L=NATIVE" ELSE DISPLAY "L=NO" END-IF
           MOVE "B" TO X
           IF X IS L DISPLAY "L=PCS" END-IF
           MOVE LOW-VALUE TO X
           IF X = "B" DISPLAY "RUNLV=B" END-IF
           MOVE NX"0000" TO N
           IF N IS LN DISPLAY "LN=NATIVE" ELSE DISPLAY "LN=NO" END-IF
           MOVE NX"FFFF" TO N
           IF N IS HN DISPLAY "HN=NATIVE" ELSE DISPLAY "HN=NO" END-IF
           STOP RUN.
