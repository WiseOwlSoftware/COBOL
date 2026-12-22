      *>--- conformance-case
      *> id: pb7983-call-bit-floating-point-expression-below-2023
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. §2002:14.8.4.2 SR6 and §2014:14.9.4.2 SR6
      *> admit expressions "in which all operands are fixed-point
      *> numeric literals", and 4.0E0 is a floating-point one.
      *> Expected: COBOL1683 below COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB7983ES" USING V (4.0E0 / 2).
           STOP RUN.
       END PROGRAM PB7983E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983ES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY L.
           MOVE B"00001111" TO L.
           GOBACK.
       END PROGRAM PB7983ES.
