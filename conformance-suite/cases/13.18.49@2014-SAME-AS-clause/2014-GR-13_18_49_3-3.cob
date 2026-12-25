      *>--- conformance-case
      *> id: 2014-GR-13_18_49_3-3
      *> rules: [2014-GR-13.18.49.3-3, 2014-GR-13.18.49.3-5,
      *>    2014-SR-13.18.52.2-1, GR-13.18.49.4-3, GR-13.18.49.4-5]
      *> accept: {from: 2014}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:13.18.49.3 GR3; §2014:13.18.49.3 GR5; §2014:13.18.52.2
      *> SR1 (SAME AS clause). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D49STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG USAGE BINARY.
           05  SE PIC 9(4).
       01  V1 TYPE ST.
       01  P1 SAME AS SE OF V1.
       01  BCTL PIC 9(4) USAGE BINARY.
       01  SU TYPEDEF STRONG SIGN IS LEADING SEPARATE.
           05  SS PIC S9(3).
       01  V2 TYPE SU.
       01  G2.
           05  P2 SAME AS SS OF V2.
       01  OUTR SIGN IS LEADING SEPARATE.
           05  INNR SIGN IS TRAILING SEPARATE.
               10  E PIC S9(3).
               10  F PIC S9(3) SIGN IS LEADING SEPARATE.
       01  W.
           05  N SAME AS E.
       01  W2.
           05  M SAME AS F.
       PROCEDURE DIVISION.
       MAIN.
           IF FUNCTION BYTE-LENGTH(P1) = FUNCTION BYTE-LENGTH(BCTL)
               DISPLAY "USAGE SAME"
           ELSE
               DISPLAY "USAGE DIFF"
           END-IF
           MOVE -12 TO P2
           IF G2 = "-012" DISPLAY "[-012]"
               ELSE DISPLAY "OTHER SIGN" END-IF
           MOVE -12 TO N
           DISPLAY "[" W "]"
           MOVE -12 TO M
           DISPLAY "[" W2 "]"
           STOP RUN.
