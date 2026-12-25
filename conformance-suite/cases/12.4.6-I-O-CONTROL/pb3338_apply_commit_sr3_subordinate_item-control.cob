*>--- conformance-case
*> id: pb3338_apply_commit_sr3_subordinate_item-control
*> rules: [SR-12.4.6.3.3-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of pb3338_apply_commit_sr3_subordinate_item:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S3K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338S3K.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-GRP.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-GRP.
           05 WS-PART PIC X(4).
           05 WS-REST PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
