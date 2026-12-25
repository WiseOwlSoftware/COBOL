*>--- conformance-case
*> id: pb3338_apply_commit_sr11_global_file
*> rules: [SR-12.4.6.3.3-11]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr11_global_file-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR11 - "it may only be specified in the APPLY COMMIT clause of the same source
*> element": RELF is a global file of the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338sb.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF IS GLOBAL.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) GLOBAL.
       PROCEDURE DIVISION.
           CONTINUE
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SBI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3338SBI.
       END PROGRAM PB3338SB.
