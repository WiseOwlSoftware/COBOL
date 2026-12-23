      *>--- conformance-case
      *> id: pb7983-call-bit-exponentiation
      *> rules: [SR-14.9.4.3-6, 2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. "The exponentiation operator is not specified"
      *> in the subscript of a bit argument (§2002:14.8.4.2 SR6,
      *> §2014:14.9.4.2 SR6, §2023:14.9.4.3 SR6), so V (2 ** 1) is
      *> refused where V (4 / 2) is accepted
      *> (pb7983_call_bit_literal_expressions). Expected: COBOL1683.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB7983FS" USING V (2 ** 1).
           STOP RUN.
       END PROGRAM PB7983F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983FS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY L.
           MOVE B"00001111" TO L.
           GOBACK.
       END PROGRAM PB7983FS.
