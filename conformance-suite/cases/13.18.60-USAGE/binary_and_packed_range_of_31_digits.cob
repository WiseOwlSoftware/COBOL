      *>--- conformance-case
      *> id: binary_and_packed_range_of_31_digits
      *> rules: [GR-13.18.60.4-4, 2014-GR-13.18.60.3-4,
      *>    2002-GR-13.16.58.3-4, 2014-GR-13.18.60.3-10,
      *>    2002-GR-13.16.58.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR4 (BINARY; §2014:13.18.60.3 GR4 and
      *> §2002:13.16.58.3 GR4) and §2014:13.18.60.3 GR10 (PACKED-DECIMAL;
      *> §2002:13.16.58.3 GR10): "Sufficient computer storage shall be
      *> allocated by the implementor to contain the maximum range of
      *> values implied by the associated decimal picture
      *> character-string".
      *> B19 is BINARY with 19 digits, whose largest value is above
      *> 2**63 - 1; B31 and P31 have 31 digits, the most a picture may
      *> have. Each gets its largest and its smallest value and is shown
      *> through a numeric-edited item: every nine and the sign.
      *> Fails if a binary item has eight bytes at most, or a decimal
      *> one 18 or 28 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANGE31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B19 PIC S9(19) USAGE BINARY.
       01  B31 PIC S9(31) USAGE BINARY.
       01  P31 PIC S9(31) USAGE PACKED-DECIMAL.
       01  E19 PIC +9(19).
       01  E31 PIC +9(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9999999999999999999 TO B19.
           MOVE 9999999999999999999999999999999 TO B31 P31.
           PERFORM SHOW-PARA.
           MOVE -9999999999999999999 TO B19.
           MOVE -9999999999999999999999999999999 TO B31 P31.
           PERFORM SHOW-PARA.
           STOP RUN.
       SHOW-PARA.
           MOVE B19 TO E19.
           DISPLAY "B19 " E19.
           MOVE B31 TO E31.
           DISPLAY "B31 " E31.
           MOVE P31 TO E31.
           DISPLAY "P31 " E31.
