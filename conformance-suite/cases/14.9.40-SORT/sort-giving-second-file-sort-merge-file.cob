      *>--- conformance-case
      *> id: sort-giving-second-file-sort-merge-file
      *> rules: [2002-SR-14.8.36.2-8, 2014-SR-14.9.36.2-8,
      *>    SR-14.9.40.3-8, 1985-SR-XI.4.4.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sort-second-file-sort-merge-file-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.3 SR6: "File-name-2 and file-name-3 must be
      *> described in a file description entry, not in a sort-merge file
      *> description entry, in the Data Division." (§2023:14.9.40.3 SR8,
      *> §2014:14.9.36.2 SR8, §2002:14.8.36.2 SR8 the same.) The first
      *> GIVING file of the marked SORT statement is described so, the
      *> second is a sort-merge file. A compiler that checks the first
      *> alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609SG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S2 ASSIGN TO "M609SG.TM2".
           SELECT SW ASSIGN TO "M609SG.TMP".
           SELECT F1 ASSIGN TO "M609SG.IN1".
           SELECT F3 ASSIGN TO "M609SG.IN3".
           SELECT F2 ASSIGN TO "M609SG.OU2".
           SELECT F4 ASSIGN TO "M609SG.OU4".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       SD  S2.
       01  S2-REC PIC 9(4).
       FD  F1.
       01  R1 PIC 9(4).
       FD  F3.
       01  R3 PIC 9(4).
       FD  F2.
       01  R2 PIC 9(4).
       FD  F4.
       01  R4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F3.
           MOVE 1234 TO R1.
           WRITE R1.
           MOVE 1111 TO R3.
           WRITE R3.
           CLOSE F1 F3.
<<         SORT SW ASCENDING KEY SK USING F1 F3 GIVING F2 S2.
           OPEN INPUT F4.
           READ F4 AT END DISPLAY "NO RECORD".
           DISPLAY R4.
           READ F4 AT END DISPLAY "NO RECORD".
           DISPLAY R4.
           CLOSE F4.
           STOP RUN.
