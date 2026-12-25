*>--- conformance-case
*> id: g2023-apply-commit-based-file-status
*> rules: [SR-12.4.6.3.3-10]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-based-file-status-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR10 - "shall be subject to a BASED clause": WS-B, the file status item of RELF,
*> has a BASED clause. Another rule forbids it too (§2023:12.4.5.8.3 SR4), so no program breaks this
*> part alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SAB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SAB.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK
                FILE STATUS IS WS-B.
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC XX BASED.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
