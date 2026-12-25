*>--- conformance-case
*> id: apply-commit-read-lock-control
*> rules: [SR-14.9.30.3-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of
*> apply-commit-read-lock:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCREADL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcreadl.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
               AT END CONTINUE
           END-READ.
           CLOSE F.
           DISPLAY "OK"
           STOP RUN.
