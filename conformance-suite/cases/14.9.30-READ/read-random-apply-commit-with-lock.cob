      *>--- conformance-case
      *> id: read-random-apply-commit-with-lock
      *> rules: [SR-14.9.30.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: read-random-apply-commit-with-lock-control
      *> requires: [A.3-6, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.3 SR5 stands under ALL FORMATS: "If file-name-1
      *> is subject to an APPLY COMMIT clause, none of the phrases
      *> IGNORING LOCK, WITH LOCK, or WITH NO LOCK shall be specified."
      *> The marked statement is a random READ. A compiler that makes
      *> the check for a sequential READ only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RAC.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
<<         READ F WITH LOCK INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
