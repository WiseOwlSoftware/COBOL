*>--- conformance-case
*> id: pb3338_apply_commit_sr5_recursive_program
*> rules: [SR-12.4.6.3.3-5]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr5_recursive_program-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR5 - "This clause shall not be specified in a recursive source element": the
*> program has the RECURSIVE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S5 RECURSIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s5.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
