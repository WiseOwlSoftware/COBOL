      *>--- conformance-case
      *> id: w85_pb7024_char_native
      *> rules: [1989-RV-A.2.9.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1989:A.2.9.4 RV2 "If the current program collating sequence
      *> was not specified by an ALPHABET clause, the implementor
      *> determines the value." The program names no collating
      *> sequence, so its sequence is the native one (§1985:VI.4.4.4
      *> GR6) and RV2 governs CHAR. The implementor's choice is still a
      *> character "having the ordinal position equal to the value of
      *> argument-1" (§1989:A.2.9.1 p1), and position 1 is in every
      *> sequence (§1989:A.2.9.3 AR2; "The lowest ordinal position is
      *> 1", §1989:A.2.31.1 p1), so ORD of CHAR (1) is 1 whatever
      *> character the implementor determines. kb/Work PB7024: the
      *> portable form of 1989-RV-A_2_9_4-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CHNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER.
       OBJECT-COMPUTER. ANY-COMPUTER.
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
