*>--- conformance-case
*> id: pb3338_apply_commit_sr8_odo_dependency-control
*> rules: [SR-12.4.6.3.3-8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of pb3338_apply_commit_sr8_odo_dependency:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S8K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338S8K.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-T WS-N.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-N PIC 9 VALUE 1.
       01 WS-T.
           05 WS-E PIC X OCCURS 1 TO 5 DEPENDING ON WS-N.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
