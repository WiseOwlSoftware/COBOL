*>--- conformance-case
*> id: g2023-apply-commit-file-section-item
*> rules: [SR-12.4.6.3.3-3]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-file-section-item-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR3 - "data-items in the linkage, working-storage and local-storage sections":
*> RREC is the record of a file, described in the file section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338R3D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338R3D.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RREC. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-A PIC X(4).
       01 WS-B PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
