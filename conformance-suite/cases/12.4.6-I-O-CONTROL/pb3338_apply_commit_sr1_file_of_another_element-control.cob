*>--- conformance-case
*> id: pb3338_apply_commit_sr1_file_of_another_element-control
*> rules: [SR-12.4.6.3.3-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of pb3338_apply_commit_sr1_file_of_another_element:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S1K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338S1K.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) GLOBAL.
       PROCEDURE DIVISION.
           CONTINUE
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S1IK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELI ASSIGN TO "pb3338si.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RI.
       I-O-CONTROL.
           APPLY COMMIT ON RELI.
       DATA DIVISION.
       FILE SECTION.
       FD RELI.
       01 IREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RI PIC 9(4).
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3338S1IK.
       END PROGRAM PB3338S1K.
