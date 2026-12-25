*>--- conformance-case
*> id: g2023-apply-commit-overlapping-items
*> rules: [SR-12.4.6.3.3-3]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-overlapping-items-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR3 - "Multiple instances of Identifier-1 shall represent different
*> non-overlapping 01 or 77 level data-items in the linkage, working-storage and local-storage
*> sections": WS-B redefines WS-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338R3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338R3B.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-A WS-B. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-A PIC X(4).
       01 WS-B REDEFINES WS-A PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
