      *>--- conformance-case
      *> id: function-bit-argument-not-byte-aligned
      *> rules: [2002-SR-8.4.2.2.2-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: function-bit-argument-not-byte-aligned-control
      *>---
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BITF2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 1(8) USAGE BIT.
       01 L-R PIC X(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION BITF2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION BITF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BG.
          05 B16 PIC 1(16) USAGE BIT VALUE B"1111000011110000".
       01 WR PIC X(8).
       PROCEDURE DIVISION.
<<         MOVE FUNCTION BITF2(B16(2:8)) TO WR
           DISPLAY WR
           STOP RUN.
       END PROGRAM BITM2.
