*>--- conformance-case
*> id: pb3557_apply_commit_sr11_global_record_area-control
*> rules: [SR-12.4.6.3.3-11]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of pb3557_apply_commit_sr11_global_record_area:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3557RAK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3557RAK.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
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
       PROGRAM-ID. PB3557RAIK.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3557RAIK.
       END PROGRAM PB3557RAK.
