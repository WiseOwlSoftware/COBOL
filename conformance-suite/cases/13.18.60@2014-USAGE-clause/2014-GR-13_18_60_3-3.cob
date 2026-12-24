      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-3
      *> rules: [2014-GR-13.18.60.3-3, 2014-GR-14.9.46.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR3 (USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G TYPEDEF STRONG.
          05 P USAGE POINTER.
          05 Q USAGE PROGRAM-POINTER.
          05 N PIC 9.
       01 R TYPE G.
       01 NX.
          05 I USAGE INDEX.
          05 N2 PIC 9.
       01 NXR REDEFINES NX PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-F SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-P.
           DISPLAY " INVALID".
       END DECLARATIVES.
       MAIN SECTION.
       M.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE 1 TO N OF R
           VALIDATE R
           DISPLAY "R done"
           MOVE ALL "?" TO NXR
           MOVE "1" TO NXR(5:1)
           VALIDATE NX
           DISPLAY "NX done"
           STOP RUN.
