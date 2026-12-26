      *>--- conformance-case
      *> id: w85_pb7024_char_native
      *> rules: [1989-GR-A.2.9.1-p1, 1989-GR-A.2.31.1-p1]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.9.1 p1: CHAR returns "a one-character alphanumeric
      *> value that is a character in the program collating sequence
      *> having the ordinal position equal to the value of
      *> argument-1". The program names no collating sequence, so its
      *> sequence is the native one (§1985:VI.4.4.4 GR6). Position 1
      *> is in every sequence ("The lowest ordinal position is 1",
      *> §1989:A.2.31.1 p1), so whatever character the implementor
      *> returns for CHAR (1) (§1989:A.2.9.4 RV2 leaves which one to
      *> it), its ORD is 1. kb/Work PB7024: p1 under the native
      *> sequence; RV2's own content is not observable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CHNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC S9(9).
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = FUNCTION ORD (FUNCTION CHAR (1)).
           IF N = 1
               DISPLAY "OK   ORD of the native CHAR (1)"
               DISPLAY "PASS"
           ELSE
               DISPLAY "FAIL ORD of the native CHAR (1)"
               DISPLAY "FAIL"
           END-IF.
           STOP RUN.
