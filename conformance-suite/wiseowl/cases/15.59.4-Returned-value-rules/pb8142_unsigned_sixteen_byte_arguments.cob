      *>--- conformance-case
      *> id: pb8142_unsigned_sixteen_byte_arguments
      *> rules: [RV-15.59.4-1, RV-15.63.4-1, RV-15.71.4-1, RV-15.64.4-1,
      *>    RV-15.77.4-1, RV-15.13.4-1, DOC-A.1-123]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8142 - an unsigned COMP-5 item of 16 bytes (WiseOwl's
      *> native binary usage, whose capacity is its bytes') holds values
      *> up to 2 ** 128 - 1, past the signed 128-bit integer. U is
      *> 2 ** 128 - 1, stored by HIGHEST-ALGEBRAIC's rule for the item.
      *> Native arithmetic takes each argument at its exact value
      *> (DOC-A.1-123).
      *>   A  MAX (U, 1) and B  MIN (U, U - 1), the content of the
      *>      argument selected (§2023:15.59.4 RV1, §2023:15.63.4 RV1),
      *>      over 10 ** 8 to fit 31 digits; B's low-order digits by MOD
      *>   C  ORD-MAX (1, U, 2) is 2 (§2023:15.71.4 RV1)
      *>   D  MOD (U, 1000) and E  REM (U, 1000) are 455
      *>   F  BOOLEAN-OF-INTEGER (U, 130): two zeros and 128 ones
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8142U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC 9(31) COMP-5.
       01 R PIC 9(31).
       01 B PIC 1(130).
       01 R-E PIC Z(30)9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE U = 2 ** 128 - 1.
           COMPUTE R = FUNCTION MAX (U, 1) / 10 ** 8.
           MOVE R TO R-E.
           DISPLAY "A " R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION MIN (U, U - 1), 100000).
           MOVE R TO R-E.
           DISPLAY "B " R-E.
           COMPUTE R = FUNCTION ORD-MAX (1, U, 2).
           MOVE R TO R-E.
           DISPLAY "C " R-E.
           COMPUTE R = FUNCTION MOD (U, 1000).
           MOVE R TO R-E.
           DISPLAY "D " R-E.
           COMPUTE R = FUNCTION REM (U, 1000).
           MOVE R TO R-E.
           DISPLAY "E " R-E.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (U, 130) TO B.
           DISPLAY "F " B (1:4) " " B (127:4).
           STOP RUN.
