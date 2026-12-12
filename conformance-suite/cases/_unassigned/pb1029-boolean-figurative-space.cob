*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1029-boolean-figurative-space
*> rules: []
*> portable: unverified
*>---
      *> kb/Work PB1029 - ISO 8.8.2: the figurative constants a boolean expression may be are "the
      *> figurative constant ZERO (ZEROS, ZEROES)" and "the figurative constant ALL literal, where
      *> literal is a boolean literal". SPACE is neither; the refusal was bound as a boolean error node
      *> WITHOUT a diagnostic, so the program compiled clean and aborted the run unit at the COMPUTE.
      *> Expected: COBOL1511 (boolean operand) from 2002. At 85 there is no boolean COMPUTE: the
      *> operator's and the boolean data's COBOL0900 are the refusal (kb/Work PB6868).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1029NBF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 1(4) USAGE BIT VALUE B"1010".
       PROCEDURE DIVISION.
           COMPUTE WS-B = WS-B B-AND SPACE
           STOP RUN.
