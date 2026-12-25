*>--- conformance-case
*> id: block_contains_upper_bound_above_lower
*> rules: [SR-13.18.10.3-1, 2014-SR-13.18.10.2-1,
*>    2002-SR-13.16.10.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.10.3 SR1: "If integer-1 is specified, integer-2
*> shall be greater than integer-1."
*> The control of pb1217-block-contains-equal-bounds: the same
*> program with the violation removed (integer-2 is greater than
*> integer-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C149.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C5C149.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F BLOCK CONTAINS 5 TO 6 RECORDS.
       01  FR PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
