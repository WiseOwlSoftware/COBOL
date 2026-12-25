*>--- conformance-case
*> id: apply-commit-rewrite-lock-control
*> rules: [SR-14.9.35.3-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-35, A.4.3]
*> source-format: free
*>---
*> The control of
*> apply-commit-rewrite-lock:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCREWRL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcrewrl.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F.
    WRITE F-REC FROM "A".
    CLOSE F.
    OPEN I-O F.
           READ F
               AT END CONTINUE
           END-READ.
           REWRITE F-REC.
           CLOSE F.
           DISPLAY "OK"
           STOP RUN.
