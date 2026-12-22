      *>--- conformance-case
      *> id: pb7983-call-bit-expression-no-integer-2023
      *> rules: [SR-14.9.4.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. §2023:14.9.4.3 SR6 admits as the subscript of
      *> a bit argument "arithmetic expressions whose result is a
      *> positive integer", and 7 / 2 is 3.5. Expected: COBOL1683 at
      *> COBOL-2023; the older texts do not ask it
      *> (pb7983_call_bit_expression_no_integer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB7983CS" USING V (7 / 2).
           STOP RUN.
       END PROGRAM PB7983C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY L.
           MOVE B"00001111" TO L.
           GOBACK.
       END PROGRAM PB7983CS.
