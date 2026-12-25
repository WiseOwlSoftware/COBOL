*>--- conformance-case
*> id: g2023-apply-commit-based-record-item
*> rules: [SR-12.4.6.3.3-10]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-based-record-item-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR10 - "shall be subject to a BASED clause": WS-B, the item of the RECORD clause
*> of RELF, has a BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SAD.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF RECORD IS VARYING IN SIZE FROM 1 TO 10 DEPENDING ON WS-B.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC 99 BASED.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
