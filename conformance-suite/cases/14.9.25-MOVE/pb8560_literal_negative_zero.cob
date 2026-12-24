      *>--- conformance-case
      *> id: pb8560_literal_negative_zero
      *> rules: [1985-GR-VI.6.19.4-4, 2002-GR-14.8.24.3-4, 2014-GR-14.9.24.3-6, GR-14.9.25.4-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8560 - the literal -0 is a sending operand whose sign
      *> is negative. §1985:IV.4.3.5, §2002:8.5.1.4, §2014:8.5.1.4 and
      *> §2023:8.5.1.5: operational signs "are associated with signed
      *> numeric data items and signed numeric literals to indicate
      *> their algebraic properties", so the minus of -0 is an
      *> operational sign. §1985:VI.6.19.4 GR4b.1 and §2002:14.8.24.3
      *> GR4b.1: "the sign of the sending operand is placed in the
      *> receiving item"; §2014:14.9.24.3 GR6d.2.a and §2023:14.9.25.4
      *> GR6d.2.a: "the sign of the numeric value shall be represented
      *> in the receiving operand". The signs are observed as
      *> characters: SIGN IS SEPARATE fixes them, and a group is
      *> displayed as it is stored. DERIVATION:
      *>  MOVE   -0 and -0.0 into S99 LEADING and S99 TRAILING: -00 and
      *>         00-. PLUS: +0 and 0 are positive.
      *>  INIT   INITIALIZE REPLACING moves its literal: the same.
      *>  VALUE  the item holds the literal of its VALUE clause, as a
      *>         MOVE of the literal stores it: -00 and 00-.
      *>  SET    SET condition-name TO TRUE places the literal of the
      *>         condition-name's VALUE clause: -00.
      *>  ZERO   the value of -0 is zero: "Zero is considered a unique
      *>         value regardless of the sign" (§1985:VI.6.3.1.1.1,
      *>         §2023:8.8.4.2.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8560LZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  SL      PIC S99 SIGN LEADING SEPARATE.
           05  ST      PIC S99 SIGN TRAILING SEPARATE.
       01  V.
           05  VL      PIC S99 SIGN LEADING SEPARATE VALUE -0.
           05  VT      PIC S99 SIGN TRAILING SEPARATE VALUE -0.
       01  C.
           05  CL      PIC S99 SIGN LEADING SEPARATE VALUE 1.
               88  CL-NONE VALUE -0.
       PROCEDURE DIVISION.
       P0.
           MOVE -0 TO SL.
           MOVE -0.0 TO ST.
           DISPLAY "MOVE  [" R "]".
           MOVE +0 TO SL.
           MOVE 0 TO ST.
           DISPLAY "PLUS  [" R "]".
           INITIALIZE R REPLACING NUMERIC DATA BY -0.
           DISPLAY "INIT  [" R "]".
           DISPLAY "VALUE [" V "]".
           SET CL-NONE TO TRUE.
           DISPLAY "SET   [" C "]".
           IF VL = 0 AND VL IS ZERO AND VL IS NOT NEGATIVE AND CL-NONE
               DISPLAY "ZERO  [YES]"
           ELSE
               DISPLAY "ZERO  [NO]".
           STOP RUN.
