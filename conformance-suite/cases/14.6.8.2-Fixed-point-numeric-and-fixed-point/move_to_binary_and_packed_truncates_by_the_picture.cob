      *>--- conformance-case
      *> id: move_to_binary_and_packed_truncates_by_the_picture
      *> rules: [GR-14.6.8.2-4, 2014-GR-14.6.8.1-4]
      *> accept: {from: 85}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.6.8.2 GR4 (§2014:14.6.8.1 GR4): "If the receiving
      *> operand is a fixed-point numeric item, the data is aligned by
      *> decimal point and is transferred to the receiving digits with
      *> zero fill or truncation on either end as required." The
      *> receiving digits are those of the picture, four, for a binary
      *> and a packed-decimal item too: 12345 loses its high-order 1.
      *> Fails if the digits are cut to the size of the storage only,
      *> which holds 12345.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVBINPK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4 PIC 9(4) USAGE BINARY.
       01  P4 PIC 9(4) USAGE PACKED-DECIMAL.
       01  N5 PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12345 TO B4
           MOVE B4 TO N5
           DISPLAY "BINARY [" N5 "]"
           MOVE 12345 TO P4
           MOVE P4 TO N5
           DISPLAY "PACKED [" N5 "]"
           STOP RUN.
