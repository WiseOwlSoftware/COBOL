*>--- conformance-case
*> id: g2023-apply-commit-linage-item-in-file-section
*> rules: [SR-12.4.6.3.3-9]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-apply-commit-linage-item-in-file-section-control
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR9 - "and they shall only be specified in the linkage, working-storage or
*> local-storage sections": LN, the item of the LINAGE clause of RELF, is described in the file
*> section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SAE.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT AUX ASSIGN TO "pb3338au.dat".
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF LINAGE IS LN LINES.
       01 RREC PIC X(10).
       FD AUX.
       01 LN PIC 99.
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
