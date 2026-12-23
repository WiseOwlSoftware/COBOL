      *>--- conformance-case
      *> id: pb7983_call_bit_literal_expressions
      *> rules: [SR-14.9.4.3-6, SR-14.9.4.3-8,
      *>     2002-SR-14.8.4.2-6, 2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-6,
      *>    2014-SR-14.9.4.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. A bit data item passed BY REFERENCE, or
      *> returned, may be subscripted and reference-modified by
      *> "arithmetic expressions in which all operands are fixed-point
      *> numeric literals and the exponentiation operator is not
      *> specified" (§2002:14.8.4.2 SR6 and SR8, §2014:14.9.4.2 SR6 and
      *> SR8; §2023:14.9.4.3 SR6 and SR8 ask a positive integer result
      *> besides). A division and a decimal literal are such
      *> expressions: 4 / 2 and 1.5 + 0.5 are 2, 6 / 2 is 3, 18 / 2 is
      *> 9 and 16 / 2 is 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"0" TO U.
           MOVE B"11110000" TO V (2).
           CALL "PB7983AS" USING V (4 / 2).
           DISPLAY V (2).
           CALL "PB7983AS" USING BY REFERENCE V (1.5 + 0.5).
           CALL "PB7983AR" RETURNING V (6 / 2).
           DISPLAY V (3).
           MOVE ALL B"0" TO W.
           MOVE B"11001100" TO W (9:8).
           CALL "PB7983AS" USING W (18 / 2:16 / 2).
           CALL "PB7983AR" RETURNING W (2.5 * 10:24 / 3).
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB7983A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983AS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY L.
           MOVE B"00001111" TO L.
           GOBACK.
       END PROGRAM PB7983AS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983AR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
           MOVE B"10100101" TO L.
           GOBACK.
       END PROGRAM PB7983AR.
