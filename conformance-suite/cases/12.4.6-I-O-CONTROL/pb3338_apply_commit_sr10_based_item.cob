*>--- conformance-case
*> id: pb3338_apply_commit_sr10_based_item
*> rules: [SR-12.4.6.3.3-10]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr10_based_item-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR10 - "shall be subject to a BASED clause": WS-B, an operand of the clause, has
*> a BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338sa.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-B. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC X(10) BASED.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
