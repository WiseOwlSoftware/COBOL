*>--- conformance-case
*> id: apply-commit-odo-object-without-the-table
*> rules: [SR-12.4.6.3.3-8]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr8_odo_dependency-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR8: "Where there is a dependency of one data item upon another, the 01 or 77 level data items that
*> contain or refer to them shall each either or neither be specified in the list of identifiers". WS-T depends on WS-N,
*> and the clause names WS-N without WS-T.
*> Fails if only a listed table is asked for the item it depends on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P31ACO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p31aco.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF WS-N. *> <<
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
