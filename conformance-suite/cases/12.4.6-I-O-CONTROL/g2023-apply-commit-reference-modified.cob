*>--- conformance-case
*> id: g2023-apply-commit-reference-modified
*> rules: [SR-12.4.6.3.3-3]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-reference-modified-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR3 - "They shall not be reference-modified": WS-A is reference-modified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338R3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338R3C.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-A (1:2). *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-A PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
