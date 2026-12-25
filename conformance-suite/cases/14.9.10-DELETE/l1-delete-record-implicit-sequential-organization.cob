      *>--- conformance-case
      *> id: l1-delete-record-implicit-sequential-organization
      *> rules: [SR-14.9.10.3-1, 2014-SR-14.9.9.2-1,
      *>    2002-SR-14.8.9.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1-delete-record-sequential-organization-ok
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.3 SR1 (§2014:14.9.9.2 SR1, §2002:14.8.9.2 SR1):
      *> "The DELETE RECORD statement shall not be specified for a file
      *> with sequential organization." F has no ORGANIZATION clause,
      *> so sequential organization is implied. The control is the same
      *> program with ORGANIZATION IS RELATIVE. Fails if the check
      *> looks for a written ORGANIZATION clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DELN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1deln2.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
<<         DELETE F RECORD
           CLOSE F
           IF WS-ST = "00" DISPLAY "DELETED" END-IF
           STOP RUN.
