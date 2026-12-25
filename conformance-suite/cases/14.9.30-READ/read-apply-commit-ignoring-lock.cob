      *>--- conformance-case
      *> id: read-apply-commit-ignoring-lock
      *> rules: [SR-14.9.30.3-5]
      *> requires: [A.3-6, A.4.3, A.4.7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-read-lock-control
      *>---
      *> The leg of §2023:14.9.30.3 SR5: the IGNORING LOCK phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDACI.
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
           OPEN INPUT F.
<<         READ F IGNORING LOCK
               AT END CONTINUE
           END-READ.
           CLOSE F.
           STOP RUN.
