*>--- conformance-case
*> id: pb3338_apply_commit_sr2_sort_file
*> rules: [SR-12.4.6.3.3-2]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr2_sort_file-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR2 - "File-name-1 shall not represent a sort-merge file, nor a file used by
*> report writer": SRT is a sort file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s2.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
           SELECT SRT ASSIGN TO "pb3338s2.srt".
       I-O-CONTROL.
           APPLY COMMIT ON RELF SRT. *> <<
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
