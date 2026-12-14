      *>--- conformance-case
      *> id: w85_pb7024_pin_native_character_set
      *> rules: [1985-GR-III.2-p179, 1985-GR-III.2-p180,
      *>    1989-RV-A.2.9.4-2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: NOT PORTABLE. The rows are implementor-only:
      *> the native character set is "The implementor-defined
      *> character set associated with the computer specified in the
      *> OBJECT-COMPUTER paragraph" (§1985:III.2 p179), the native
      *> collating sequence
      *> "The implementor-defined collating sequence associated with the
      *> computer specified in the OBJECT-COMPUTER paragraph"
      *> (§1985:III.2 p180), and under a sequence no ALPHABET clause
      *> names "the implementor determines the value" CHAR returns
      *> (§1989:A.2.9.4 RV2). This test pins WiseOwl's own choice
      *> (docs/CONFORMANCE.md DOC-A.1-8, DOC-A.1-31): the native set is
      *> the 65,536 UTF-16 code units, one character per ordinal
      *> position, ordered by code unit, so a character's ordinal is its
      *> code unit plus 1. The program names no PROGRAM COLLATING
      *> SEQUENCE, so "the program collating sequence is the native
      *> collating sequence" (§1985:VI.4.4.4 GR6).
      *>   P179: ORD of "A", "a", "0" and space is 66, 98, 49 and 33;
      *>   LOW-VALUE is ordinal 1 and HIGH-VALUE ordinal 65536 (U+FFFF).
      *>   P180: "a" follows "Z", "0" precedes "A", space precedes "0".
      *>   RV2: each native position holds one character, so CHAR (n)
      *>   is code unit n - 1: CHAR (98) is "a", CHAR (66) is "A",
      *>   CHAR (1) is LOW-VALUE and CHAR (65536) is HIGH-VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PNCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E     PIC ZZZZ9.
       01  C     PIC X.
       01  UC-A  PIC X VALUE "A".
       01  LC-A  PIC X VALUE "a".
       01  UC-Z  PIC X VALUE "Z".
       01  D-0   PIC X VALUE "0".
       01  SP    PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       P0.
           COMPUTE E = FUNCTION ORD (UC-A).
           DISPLAY "P179 ORD A " E.
           COMPUTE E = FUNCTION ORD (LC-A).
           DISPLAY "P179 ORD a " E.
           COMPUTE E = FUNCTION ORD (D-0).
           DISPLAY "P179 ORD 0 " E.
           COMPUTE E = FUNCTION ORD (SP).
           DISPLAY "P179 ORD SPACE " E.
           MOVE LOW-VALUE TO C.
           COMPUTE E = FUNCTION ORD (C).
           DISPLAY "P179 ORD LOW-VALUE " E.
           MOVE HIGH-VALUE TO C.
           COMPUTE E = FUNCTION ORD (C).
           DISPLAY "P179 ORD HIGH-VALUE " E.
           IF LC-A > UC-Z
               DISPLAY "P180 a AFTER Z"
           ELSE
               DISPLAY "P180 a NOT AFTER Z"
           END-IF.
           IF D-0 < UC-A
               DISPLAY "P180 0 BEFORE A"
           ELSE
               DISPLAY "P180 0 NOT BEFORE A"
           END-IF.
           IF SP < D-0
               DISPLAY "P180 SPACE BEFORE 0"
           ELSE
               DISPLAY "P180 SPACE NOT BEFORE 0"
           END-IF.
           MOVE FUNCTION CHAR (98) TO C.
           DISPLAY "RV2 CHAR 98 [" C "]".
           MOVE FUNCTION CHAR (66) TO C.
           DISPLAY "RV2 CHAR 66 [" C "]".
           MOVE FUNCTION CHAR (1) TO C.
           IF C = LOW-VALUE
               DISPLAY "RV2 CHAR 1 IS LOW-VALUE"
           ELSE
               DISPLAY "RV2 CHAR 1 IS NOT LOW-VALUE"
           END-IF.
           MOVE FUNCTION CHAR (65536) TO C.
           IF C = HIGH-VALUE
               DISPLAY "RV2 CHAR 65536 IS HIGH-VALUE"
           ELSE
               DISPLAY "RV2 CHAR 65536 IS NOT HIGH-VALUE"
           END-IF.
           STOP RUN.
