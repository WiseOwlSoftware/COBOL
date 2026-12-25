      *>--- conformance-case
      *> id: function-bit-argument-inside-a-byte
      *> rules: [SR-8.4.3.2.3-14, 2014-SR-8.4.2.2.2-14,
      *>    2002-SR-8.4.2.2.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: function-bit-argument-inside-a-byte-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR14 (§2014:8.4.2.2.2 SR14, §2002:8.4.2.2.2
      *> SR12): where the formal parameter is BY REFERENCE and
      *> argument-1 is a bit data item, argument-1 "shall be described
      *> such that it is aligned on a byte boundary". B follows three
      *> bits, so it starts at the fourth bit of a byte
      *> (§2023:8.5.1.6.3).
      *> A compiler that looks at the leftmost position of a reference
      *> modification alone fails.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FBUNAN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
       MAIN-P.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FBUNAN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBUNAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FBUNAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  F PIC 1(3) USAGE BIT.
           05  B PIC 1(8) USAGE BIT.
       01  R PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"110" TO F
           MOVE B"10100101" TO B
<<         MOVE FUNCTION FBUNAN (B) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM PBUNAN.
