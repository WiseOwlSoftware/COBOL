*>--- conformance-case
*> id: pb3338_apply_commit_sr1_file_of_another_element
*> rules: [SR-12.4.6.3.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr1_file_of_another_element-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR1 - "File-name-1 shall be specified in the FILE-CONTROL paragraph of the
*> source element that contains this clause": RELF is a file of the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s1.dat"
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
       PROGRAM-ID. PB3338S1I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELI ASSIGN TO "pb3338si.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RI.
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELI.
       01 IREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RI PIC 9(4).
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB3338S1I.
       END PROGRAM PB3338S1.
