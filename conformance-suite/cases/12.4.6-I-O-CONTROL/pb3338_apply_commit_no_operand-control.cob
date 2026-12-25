*>--- conformance-case
*> id: pb3338_apply_commit_no_operand-control
*> rules: [SR-12.4.6.3.3-4, FMT-12.4.6.3.2]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of pb3338_apply_commit_no_operand:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338NOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338NOK.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           STOP RUN.
