      *>--- conformance-case
      *> id: pb8560_max_min_content_sign
      *> rules: [2002-RV-15.47.3-1, 2002-RV-15.47.3-2, 2002-RV-15.51.3-1, 2002-RV-15.51.3-2, 2014-RV-15.55.3-1, 2014-RV-15.55.3-2, 2014-RV-15.59.3-1, 2014-RV-15.59.3-2, RV-15.59.4-1, RV-15.59.4-2, RV-15.63.4-1, RV-15.63.4-2, 2002-GR-14.8.24.3-4, 2014-GR-14.9.24.3-6, GR-14.9.25.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8560 - MAX and MIN return an argument's CONTENT, its
      *> sign included. §2023:15.59.4 RV1 (§2002:15.47.3 RV1 and
      *> §2014:15.55.3 RV1 the same): "The returned value is the content
      *> of the argument-1 having the greatest value"; MIN's is that of
      *> "the least value" (§2023:15.63.4 RV1). RV2: of equal values,
      *> "the content of the argument-1 returned is the leftmost
      *> argument-1 having that value". The MOVE of the function then
      *> places the sign of its sending operand. NZ is -00 (MOVE -100 TO
      *> S99, the sender's sign), and "Zero is considered a unique value
      *> regardless of the sign" (§2023:8.8.4.2.4), so NZ and PZ (+00)
      *> are equal and the leftmost is returned. DERIVATION:
      *>  MAX ONE    MAX(NZ NZ): -00.      MAX LEFT   (NZ PZ): -00.
      *>  MAX RIGHT  MAX(PZ NZ): +00.      MAX MINUS  (-5 NZ): -00.
      *>  MIN ONE    MIN(NZ 5): -00.       MIN RIGHT  (PZ NZ): +00.
      *>  NESTED     MAX(MIN(NZ 5) -5): -00.
      *>  TABLE      MAX(T(ALL)), every element -00: -00.
      *>  VALUE      ABS(NZ), an absolute value: +00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8560MX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S3          PIC S999 VALUE -100.
       01  NZ          PIC S99.
       01  PZ          PIC S99 VALUE 0.
       01  TB.
           05  T       PIC S99 OCCURS 3.
       01  R.
           05  L       PIC S99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       P0.
           MOVE S3 TO NZ T(1) T(2) T(3).
           MOVE FUNCTION MAX(NZ NZ) TO L.
           DISPLAY "MAX ONE   [" R "]".
           MOVE FUNCTION MAX(NZ PZ) TO L.
           DISPLAY "MAX LEFT  [" R "]".
           MOVE FUNCTION MAX(PZ NZ) TO L.
           DISPLAY "MAX RIGHT [" R "]".
           MOVE FUNCTION MAX(-5 NZ) TO L.
           DISPLAY "MAX MINUS [" R "]".
           MOVE FUNCTION MIN(NZ 5) TO L.
           DISPLAY "MIN ONE   [" R "]".
           MOVE FUNCTION MIN(PZ NZ) TO L.
           DISPLAY "MIN RIGHT [" R "]".
           MOVE FUNCTION MAX(FUNCTION MIN(NZ 5) -5) TO L.
           DISPLAY "NESTED    [" R "]".
           MOVE FUNCTION MAX(T(ALL)) TO L.
           DISPLAY "TABLE     [" R "]".
           MOVE FUNCTION ABS(NZ) TO L.
           DISPLAY "VALUE     [" R "]".
           STOP RUN.
