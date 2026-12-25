      *>--- conformance-case
      *> id: binary_packed_and_computational_values
      *> rules: [GR-13.18.60.4-4, GR-13.18.60.4-6,
      *>    2002-GR-13.16.58.3-6, 2002-GR-13.16.58.3-4,
      *>    2002-GR-13.16.58.3-10, GR-13.18.60.4-11, SR-13.18.40.3-31]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3: for USAGE BINARY (GR4) and USAGE PACKED-
      *> DECIMAL (GR10), "Sufficient computer storage shall be
      *> allocated by the implementor to contain the maximum range
      *> of values implied by the associated decimal picture
      *> character-string": the largest and the smallest value of
      *> S9(4), 9(5) and S9(18) are held, and of S9(3)V99 with its
      *> scale.
      *> For USAGE COMPUTATIONAL (GR6) the radix, the format and
      *> the range are the implementor's, so no limit is shown for
      *> it. That it represents a numeric item is not: the usage
      *> "does not affect the use of the data item" (GR2), so an
      *> item holds 12, takes part in a computation with a scale,
      *> and has a sign: 12.5 less 20 is -7.5.
      *> Fails if an item is too small for its picture, loses its
      *> sign or holds a decimal fraction inexactly.
      *> §2023:13.18.60.4 GR4 and GR6 keep the rules for BINARY and
      *> COMPUTATIONAL; GR10 for PACKED-DECIMAL. Fails if an item does
      *> not hold the range or the sign of its PICTURE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4 PIC S9(4) USAGE BINARY.
       01  B5 PIC 9(5) BINARY.
       01  B18 PIC S9(18) BINARY.
       01  P4 PIC S9(4) USAGE PACKED-DECIMAL.
       01  P18 PIC S9(18) PACKED-DECIMAL.
       01  BV PIC S9(3)V99 BINARY.
       01  PV PIC S9(3)V99 PACKED-DECIMAL.
       01  C4 PIC S9(4) USAGE COMPUTATIONAL.
       01  CV PIC S9(3)V9 USAGE COMP.
       01  E4 PIC +9(4).
       01  E5 PIC ZZZZ9.
       01  E18 PIC +9(18).
       01  EV PIC +9(3).99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9999 TO B4 P4
           MOVE B4 TO E4
           DISPLAY E4
           MOVE P4 TO E4
           DISPLAY E4
           MOVE -9999 TO B4 P4
           MOVE B4 TO E4
           DISPLAY E4
           MOVE P4 TO E4
           DISPLAY E4
           MOVE 99999 TO B5
           MOVE B5 TO E5
           DISPLAY E5
           MOVE 999999999999999999 TO B18
           MOVE B18 TO E18
           DISPLAY E18
           MOVE -999999999999999999 TO B18 P18
           MOVE B18 TO E18
           DISPLAY E18
           MOVE P18 TO E18
           DISPLAY E18
           MOVE -999.99 TO BV PV
           ADD 0.01 TO BV PV
           MOVE BV TO EV
           DISPLAY EV
           MOVE PV TO EV
           DISPLAY EV
           MOVE 12 TO C4
           MOVE C4 TO E4
           DISPLAY E4
           COMPUTE CV = C4 + 0.5 - 20
           MOVE CV TO EV
           DISPLAY EV
           STOP RUN.
