      *>--- conformance-case
      *> id: function_bit_argument_reference_modified_control
      *> rules: [SR-8.4.3.2.3-14, 2014-SR-8.4.2.2.2-14, GR-8.4.3.3.4-6,
      *>    2014-GR-8.4.2.3.3-6, GR-8.4.3.3.4-5, 2014-GR-8.4.2.3.3-5,
      *>    2002-GR-8.4.2.3.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of the function-bit-slice tests. §2023:8.4.3.2.3
      *> SR14 (§2014:8.4.2.2.2 SR14): the leftmost position of the
      *> argument is a numeric literal and the slice begins at a byte
      *> boundary, its ninth bit. The function returns the eight bits
      *> it was given, 10100011.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FBSLCC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FBSLCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBSLCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FBSLCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B16 PIC 1(16) USAGE BIT VALUE B"1111000010100011".
       01  L PIC 99 VALUE 9.
       01  R PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FBSLCC (B16 (9:8)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM PBSLCC.
