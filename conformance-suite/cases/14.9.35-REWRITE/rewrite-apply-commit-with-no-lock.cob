      *>--- conformance-case
      *> id: rewrite-apply-commit-with-no-lock
      *> rules: [SR-14.9.35.3-5]
      *> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-rewrite-lock-control
      *>---
      *> The leg of §2023:14.9.35.3 SR5: the WITH NO LOCK phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWACN.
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
           OPEN I-O F.
           READ F
               AT END CONTINUE
           END-READ.
<<         REWRITE F-REC WITH NO LOCK.
           CLOSE F.
           STOP RUN.
