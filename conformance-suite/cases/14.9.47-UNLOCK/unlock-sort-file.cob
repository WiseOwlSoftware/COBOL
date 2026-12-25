      *>--- conformance-case
      *> id: unlock-sort-file
      *> rules: [SR-14.9.47.3-1, 2014-SR-14.9.43.2-1,
      *>     2002-SR-14.8.43.2-1, SR-9.1.19-p2, 2002-SR-13.3.5.2-3,
      *>    2014-SR-13.4.5.2-3, SR-13.4.6.3-3, 2002-SR-9.1.16-p2,
      *>    2014-SR-9.1.16-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: unlock-sort-merge-refusal-control
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> ISO 14.9.47.3 SR1: "File-name-1 shall not refer to a sort file
      *> or a merge file." The marked line breaks it: MW is the merge
      *> file of the MERGE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGSR1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "NEGSR11.dat".
           SELECT F2 ASSIGN TO "NEGSR12.dat".
           SELECT F3 ASSIGN TO "NEGSR13.dat".
           SELECT SW ASSIGN TO "NEGSR1s.dat".
           SELECT MW ASSIGN TO "NEGSR1m.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       SD SW.
       01 SWR PIC X(4).
       SD MW.
       01 MWR PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1.
           WRITE R1 FROM "AAAA".
           CLOSE F1.
           SORT SW ON ASCENDING KEY SWR USING F1 GIVING F2.
           MERGE MW ON ASCENDING KEY MWR USING F1 F2 GIVING F3.
           OPEN INPUT F3.
<<         UNLOCK MW.
           CLOSE F3.
           DISPLAY "OK".
           STOP RUN.
