      *>--- conformance-case
      *> id: function-bit-slice-leftmost-position-is-zero
      *> rules: [SR-8.4.3.2.3-14]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: function_bit_argument_reference_modified_control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR14: the leftmost position in a reference
      *> modification of a bit argument whose formal parameter is BY
      *> REFERENCE is of "numeric literals or arithmetic expressions
      *> whose result is a positive integer". On the marked line the
      *> result is 0.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FBSLC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 1(8) USAGE BIT.
       01  L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FBSLC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBSLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FBSLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B16 PIC 1(16) USAGE BIT VALUE B"1111000010100011".
       01  L PIC 99 VALUE 9.
       01  R PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION FBSLC (B16 (9 - 9:8)) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM PBSLC.
