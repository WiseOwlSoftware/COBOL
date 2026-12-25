      *>--- conformance-case
      *> id: unlock-sort-merge-refusal-control
      *> rules: [SR-14.9.47.3-1, 2014-SR-14.9.43.2-1,
      *>     2002-SR-14.8.43.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The legal twin of UNLOCK on a sort file or a merge file (ISO
      *> 14.9.47.3 SR1): the same program unlocks the sequential file
      *> that the MERGE wrote.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4ULKOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4ULKOK1.dat".
           SELECT F2 ASSIGN TO "C4ULKOK2.dat".
           SELECT F3 ASSIGN TO "C4ULKOK3.dat".
           SELECT SW ASSIGN TO "C4ULKOKs.dat".
           SELECT MW ASSIGN TO "C4ULKOKm.dat".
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
           UNLOCK F3 RECORDS.
           CLOSE F3.
           DISPLAY "OK".
           STOP RUN.
