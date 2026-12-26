      *>--- conformance-case
      *> id: set_nearest_to_zero_fixed_point
      *> rules: [GR-14.9.39.4-36, 2014-GR-14.9.35.3-36, SR-14.9.39.3-31,
      *>    2014-SR-14.9.35.2-31]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR36a: "the content is set to the nonzero
      *> value nearest to zero permitted by the specifications of
      *> identifier-14"; GR36c: the SIGN phrase gives the sign;
      *> "otherwise, the sign of the content of identifier-14 is set to
      *> indicate that the content is positive".
      *>
      *> Each value follows from the PICTURE: a one in the last digit
      *> position. S9(4)V99 gives 0.01, 9(3) gives 1, 9(2)PP gives 100,
      *> VPP9 gives 0.001. Each item holds another value first. The
      *> values are shown through an edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC S9(4)V99 VALUE -12.34.
       01  B PIC 9(3) VALUE 0.
       01  C PIC 9(2)PP VALUE 9900.
       01  D PIC VPP9 VALUE 0.009.
       01  E PIC +9(4).9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF A TO NEAREST-TO-ZERO.
           MOVE A TO E.
           DISPLAY "A " E.
           SET CONTENT OF A TO NEAREST-TO-ZERO SIGN NEGATIVE.
           MOVE A TO E.
           DISPLAY "A " E.
           SET CONTENT OF A TO NEAREST-TO-ZERO SIGN POSITIVE.
           MOVE A TO E.
           DISPLAY "A " E.
           SET CONTENT OF B C D TO NEAREST-TO-ZERO.
           MOVE B TO E.
           DISPLAY "B " E.
           MOVE C TO E.
           DISPLAY "C " E.
           MOVE D TO E.
           DISPLAY "D " E.
           STOP RUN.
