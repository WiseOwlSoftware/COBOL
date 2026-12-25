*>--- conformance-case
*> id: g2023-apply-commit-based-linage-item
*> rules: [SR-12.4.6.3.3-10]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-based-linage-item-control
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR10 - "shall be subject to a BASED clause": WS-B, the item of the LINAGE clause
*> of RELF, has a BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SAC.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF LINAGE IS WS-B LINES.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC 99 BASED.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
