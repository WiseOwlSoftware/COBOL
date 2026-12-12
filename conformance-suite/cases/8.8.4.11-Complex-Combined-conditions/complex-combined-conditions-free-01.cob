*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: logical_xor
*> rules: [FMT-8.8.4.11.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 8.8.4.9 / 8.8.4.11.3 — logical exclusive-or (XOR / EXCLUSIVE-OR): true iff exactly one operand
      *> condition is true. Precedence NOT > AND > XOR > OR, so `A OR B XOR C` parses as `A OR (B XOR C)`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XORTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01 WS-B PIC 9 VALUE 0.
       01 WS-C PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF WS-A = 1 XOR WS-B = 1 DISPLAY "1T" ELSE DISPLAY "1F" END-IF.
           IF WS-A = 1 XOR WS-C = 1 DISPLAY "2T" ELSE DISPLAY "2F" END-IF.
           IF WS-B = 1 XOR WS-B = 1 DISPLAY "3T" ELSE DISPLAY "3F" END-IF.
           IF WS-A = 1 OR WS-B = 1 XOR WS-C = 1 DISPLAY "4T" ELSE DISPLAY "4F" END-IF.
           GOBACK.
END PROGRAM XORTEST.
*>--- test
*> id: pb1392-partial-xor-below-2023
*> rules: [FMT-8.8.4.11.2]
*> portable: unverified
*>---
      *> kb/Work PB1392 (fixed with PB1390) — the EXCLUSIVE-OR / XOR connective (ISO §2023:8.8.4.9) is a COBOL-2023
      *> addition (Annex E.2 item 25), and an EVALUATE partial expression is "a sequence of COBOL words such that,
      *> were it preceded by the corresponding selection subject, a conditional expression would result"
      *> (§2023:14.9.13.3 SR7d) — so an XOR inside one is the same 2023 connective. The introduction gate hung off the
      *> condition's own XOR tier only, so `WHEN > 5 XOR < 3` compiled clean below 2023; it now recognizes the ONE
      *> xorOperator rule every tier spells the connective through (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W68NPX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE A
             WHEN > 5 XOR < 3 DISPLAY "W1"
             WHEN OTHER DISPLAY "W2"
           END-EVALUATE
           STOP RUN.
