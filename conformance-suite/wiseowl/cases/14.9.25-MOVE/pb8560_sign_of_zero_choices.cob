      *>--- conformance-case
      *> id: pb8560_sign_of_zero_choices
      *> rules: [GR-14.9.25.4-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8560 - THE SIGN OF A ZERO WHERE IT RESTS ON WISEOWL'S
      *> REPRESENTATIONS AND CHOICES (docs/conformance/3/
      *> D-EDIT-SIGN-ZERO.md).
      *>  COMPUTE, ADD, -0.4, -0   an arithmetic statement stores a
      *>           value, and no edition gives a zero result a sign: it
      *>           is stored positive, whatever sign its operand held.
      *>  VIA PACK, PACK VAL, PACK INI, PACK ON   a PACKED-DECIMAL
      *>           item's sign nibble, C or D, is apart from its digits
      *>           (DOC-A.1-215), so it holds the sign of the sending
      *>           operand over a zero, as a DISPLAY item does
      *>           (§1985:VI.6.19.4 GR4b.1, §2023:14.9.25.4 GR6d.2.a),
      *>           and hands it on.
      *>  VIA BIN  a BINARY item is two's complement (DOC-A.1-205),
      *>           which has one zero: positive.
      *>  PACK DIS the numeric DISPLAY form shows a packed zero as +00
      *>           (the conversion is the implementor's, DOC-A.1-56).
      *>  PACK VALUE   zero whatever its sign: equal to 0, not NEGATIVE.
      *>  PACK ADD arithmetic on a packed negative zero: +01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8560CH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S3          PIC S999 VALUE -100.
       01  P2          PIC S99 PACKED-DECIMAL.
       01  P3          PIC S9(3)V9 PACKED-DECIMAL.
       01  PV          PIC S99 PACKED-DECIMAL VALUE -0.
       01  B2          PIC S99 BINARY.
       01  NZ          PIC S99 SIGN LEADING SEPARATE.
       01  R.
           05  SL      PIC S99 SIGN LEADING SEPARATE.
           05  ST      PIC S99 SIGN TRAILING SEPARATE.
       PROCEDURE DIVISION.
       P0.
           MOVE S3 TO NZ.
           COMPUTE SL = NZ.
           COMPUTE ST = NZ.
           DISPLAY "COMPUTE  [" R "]".
           COMPUTE SL = -0.4.
           COMPUTE ST = -0.4.
           DISPLAY "-0.4     [" R "]".
           COMPUTE SL = -0.
           COMPUTE ST = -0.
           DISPLAY "-0       [" R "]".
           MOVE S3 TO SL ST.
           ADD 0 TO SL ST.
           DISPLAY "ADD      [" R "]".
           MOVE S3 TO P2.
           MOVE P2 TO SL ST.
           DISPLAY "VIA PACK [" R "]".
           MOVE PV TO SL ST.
           DISPLAY "PACK VAL [" R "]".
           INITIALIZE P2 REPLACING NUMERIC DATA BY -100.
           MOVE P2 TO SL ST.
           DISPLAY "PACK INI [" R "]".
           MOVE P2 TO P3.
           MOVE P3 TO SL ST.
           DISPLAY "PACK ON  [" R "]".
           DISPLAY "PACK DIS [" P2 "]".
           IF P2 = 0 AND P2 IS ZERO AND P2 IS NOT NEGATIVE
               DISPLAY "PACK VALUE [ZERO]".
           ADD 1 TO P2.
           DISPLAY "PACK ADD [" P2 "]".
           MOVE S3 TO B2.
           MOVE B2 TO SL ST.
           DISPLAY "VIA BIN  [" R "]".
           STOP RUN.
