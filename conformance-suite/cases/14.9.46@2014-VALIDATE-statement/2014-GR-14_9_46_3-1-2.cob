      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-1-2
      *> rules: [2014-GR-14.9.46.3-1]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.3 GR1 (VALIDATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1   PIC N(4) VALUE N"....".
       01  OB   PIC 1(4) VALUE B"0000".
       01  OBE  PIC X(4).
       01  REC.
           05  NG GROUP-USAGE NATIONAL DEFAULT N"ZZ77"
                  DESTINATION IS O1.
               88  VALUE N"ZZ77" VALID.
               10  N1 PIC N(2).
               10  N2 PIC 9(2).
           05  BG GROUP-USAGE BIT DESTINATION IS OB.
               88  VALUE B"1010" INVALID.
               10  B1 PIC 1(2).
               10  B2 PIC 1(2).
           05  FILLER PIC X.
       01  S.
           05  S1 PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR NG
                        VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR NG
                        VALIDATE-STATUS "V" WHEN NO ERROR FOR NG.
           05  S2 PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR BG
                        VALIDATE-STATUS "V" WHEN NO ERROR FOR BG.
       PROCEDURE DIVISION.
       M1.
           MOVE ALL N" " TO NG
           MOVE B"1010" TO BG
           VALIDATE REC
           MOVE OB TO OBE
           DISPLAY "1 [" O1 "][" OBE "][" S "]"
           MOVE N"AB12" TO NG
           MOVE B"0110" TO BG
           VALIDATE REC
           MOVE OB TO OBE
           DISPLAY "2 [" O1 "][" OBE "][" S "]"
           MOVE N"AB1X" TO NG
           VALIDATE REC
           DISPLAY "3 [" O1 "][" S "]"
           STOP RUN.
