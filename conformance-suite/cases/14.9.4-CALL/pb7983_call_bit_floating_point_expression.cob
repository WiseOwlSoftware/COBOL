      *>--- conformance-case
      *> id: pb7983_call_bit_floating_point_expression
      *> rules: [SR-14.9.4.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. §2023:14.9.4.3 SR6 admits as the subscript of
      *> a bit argument "arithmetic expressions whose result is a
      *> positive integer, in which all operands are numeric literals",
      *> floating-point ones included: 4.0E0 / 2 is 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"0" TO U.
           MOVE B"11110000" TO V (2).
           CALL "PB7983DS" USING V (4.0E0 / 2).
           DISPLAY V (2).
           STOP RUN.
       END PROGRAM PB7983D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983DS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY L.
           MOVE B"00001111" TO L.
           GOBACK.
       END PROGRAM PB7983DS.
