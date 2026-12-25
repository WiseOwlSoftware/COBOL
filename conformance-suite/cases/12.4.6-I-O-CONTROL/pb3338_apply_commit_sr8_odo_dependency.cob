*>--- conformance-case
*> id: pb3338_apply_commit_sr8_odo_dependency
*> rules: [SR-12.4.6.3.3-8]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr8_odo_dependency-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR8 - "shall each either or neither be specified in the list of identifiers":
*> WS-T depends on WS-N, which the clause does not name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338S8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338s8.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-T. *> <<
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
