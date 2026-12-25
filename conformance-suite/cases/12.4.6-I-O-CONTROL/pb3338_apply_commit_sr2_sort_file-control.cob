*>--- conformance-case
*> id: pb3338_apply_commit_sr2_sort_file-control
*> rules: [SR-12.4.6.3.3-2, GR-9.1.18.2-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of pb3338_apply_commit_sr2_sort_file:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S2K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338S2K.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
           SELECT SRT ASSIGN TO "PB3338S2K.srt".
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       SD SRT.
       01 SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
