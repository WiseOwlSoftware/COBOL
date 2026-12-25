*>--- conformance-case
*> id: pb3338_apply_commit_no_operand
*> rules: [SR-12.4.6.3.3-4, FMT-12.4.6.3.2]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_no_operand-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR4 - "At least one file or data-item shall be specified": the clause names
*> none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338NO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338no.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           STOP RUN.
