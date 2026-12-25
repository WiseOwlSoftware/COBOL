*>--- conformance-case
*> id: pb3557_apply_commit_sr11_global_record_area
*> rules: [SR-12.4.6.3.3-11]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3557_apply_commit_sr11_global_record_area-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR11 - "it may only be specified in the APPLY COMMIT clause of the same source
*> element": RREC is the record area of a global file of the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3557ra.dat"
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
       PROGRAM-ID. PB3557RAI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON RREC. *> <<
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3557RAI.
       END PROGRAM PB3557RA.
