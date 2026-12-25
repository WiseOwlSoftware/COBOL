      *>--- conformance-case
      *> id: function-bit-argument-inside-a-byte-control
      *> rules: [SR-8.4.3.2.3-14, 2014-SR-8.4.2.2.2-14,
      *>    2002-SR-8.4.2.2.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of function-bit-argument-inside-a-byte: B follows
      *> eight bits, so it starts at a byte boundary (§2023:8.5.1.6.3).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FBUNAC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
       MAIN-P.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FBUNAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBUNAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FBUNAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  F PIC 1(8) USAGE BIT.
           05  B PIC 1(8) USAGE BIT.
       01  R PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"110" TO F
           MOVE B"10100101" TO B
           MOVE FUNCTION FBUNAC (B) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM PBUNAC.
