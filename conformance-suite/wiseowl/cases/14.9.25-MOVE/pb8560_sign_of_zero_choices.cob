      *>--- conformance-case
      *> id: pb8560_sign_of_zero_choices
      *> rules: [GR-14.9.25.4-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8560 - WISEOWL'S CHOICES where no edition says which
      *> sign a zero has (docs/conformance/3/D-EDIT-SIGN-ZERO.md). None
      *> of these lines is a requirement of the standard.
      *>  LIT -0   no rule says whether a minus written before a zero is
      *>           a sign to carry: a positive zero.
      *>  COMPUTE, ADD, -0.4   an arithmetic statement stores a value;
      *>           zero is stored positive, whatever sign its operand
      *>           held.
      *>  VIA PACK, VIA BIN    a zero moved into PACKED-DECIMAL or
      *>           BINARY is positive, "the representation of any
      *>           algebraic sign" being the implementor's (§2023:
      *>           13.18.60.4 GR11), and so is that zero moved on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8560CH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S3          PIC S999 VALUE -100.
       01  P2          PIC S99 PACKED-DECIMAL.
       01  B2          PIC S99 BINARY.
       01  NZ          PIC S99 SIGN LEADING SEPARATE.
       01  R.
           05  SL      PIC S99 SIGN LEADING SEPARATE.
           05  ST      PIC S99 SIGN TRAILING SEPARATE.
       PROCEDURE DIVISION.
       P0.
           MOVE -0 TO SL ST.
           DISPLAY "LIT -0   [" R "]".
           MOVE S3 TO NZ.
           COMPUTE SL = NZ.
           COMPUTE ST = NZ.
           DISPLAY "COMPUTE  [" R "]".
           COMPUTE SL = -0.4.
           COMPUTE ST = -0.4.
           DISPLAY "-0.4     [" R "]".
           MOVE S3 TO SL ST.
           ADD 0 TO SL ST.
           DISPLAY "ADD      [" R "]".
           MOVE S3 TO P2.
           MOVE P2 TO SL ST.
           DISPLAY "VIA PACK [" R "]".
           MOVE S3 TO B2.
           MOVE B2 TO SL ST.
           DISPLAY "VIA BIN  [" R "]".
           STOP RUN.
