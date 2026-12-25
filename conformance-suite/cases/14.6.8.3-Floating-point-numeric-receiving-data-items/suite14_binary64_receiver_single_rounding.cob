      *>--- conformance-case
      *> id: suite14_binary64_receiver_single_rounding
      *> rules: [GR-14.6.8.3-2, 2014-GR-14.6.8.2-2, GR-14.6.8.2-1,
      *>    2014-GR-14.6.8.1-1]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2014:14.6.8.2 GR2: "the algebraic value is converted and
      *> transferred to the receiving data item in a manner consistent
      *> with the specifications of ISO/IEC/IEEE 60559:2011"
      *> §2014:14.6.8.1 GR1: "the value is treated as if it had been
      *> converted to a fixed-point value"
      *> The value halfway between 1 and the next binary64 value, 1 + 2
      *> ** -52, is 1.00000000000000011102230246251565.... The first
      *> sender is above it and gives 1.00000000000000022204..., the
      *> second is below it and gives 1; a conversion through fewer
      *> digits gives one value for both. The binary64 value nearest to
      *> 8.2 is 8.19999999999999928945726423989981..., and the
      *> numeric-edited receiver takes that value truncated at its 28
      *> decimal places, not 8.2. 1234.5625 is exact and is truncated to
      *> 1,234.56.
      *> The value halfway between 1 and the next binary32 value, 1 + 2
      *> ** -23, is 1.000000059604644775390625. The value moved to B32
      *> is above it and gives 1.00000011920928955078125; a conversion
      *> by way of binary64 has the halfway value and gives 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1OSMQHQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE FLOAT-BINARY-64.
       01 HI PIC 9V9(30)
          VALUE 1.000000000000000111022302462516.
       01 LO PIC 9V9(30)
          VALUE 1.000000000000000111022302462515.
       01 B32 USAGE FLOAT-BINARY-32.
       01 E PIC 9.9(28).
       01 E2 PIC Z,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE HI TO B
           MOVE B TO E
           DISPLAY E
           MOVE LO TO B
           MOVE B TO E
           DISPLAY E
           MOVE 8.2 TO B
           MOVE B TO E
           DISPLAY E
           MOVE 1234.5625 TO B
           MOVE B TO E2
           DISPLAY E2
           MOVE 1.0000000596046448 TO B32
           MOVE B32 TO E
           DISPLAY E
           STOP RUN.
