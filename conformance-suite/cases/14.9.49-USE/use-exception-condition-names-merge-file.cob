      *>--- conformance-case
      *> id: use-exception-condition-names-merge-file
      *> rules: [SR-14.9.49.3-2, 2014-SR-14.9.45.2-2,
      *>     2002-SR-14.8.45.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-sort-merge-file-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR2: "File-name-1 or file-name-2 shall not be a
      *> sort or a merge file." The marked line breaks it: file-name-2
      *> is a merge file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4USEMF3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4USEMF3F1.dat".
           SELECT F2 ASSIGN TO "C4USEMF3F2.dat".
           SELECT F3 ASSIGN TO "C4USEMF3F3.dat".
           SELECT SW ASSIGN TO "C4USEMF3SW.dat".
           SELECT MW ASSIGN TO "C4USEMF3MW.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD F3.
       01 F3-R PIC X(4).
       SD SW.
       01 SW-R PIC X(4).
       SD MW.
       01 MW-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F2.
       E1P.
           CONTINUE.
<<     E2 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O FILE MW.
       E2P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           WRITE F1-R FROM "AAAA".
           CLOSE F1.
           SORT SW ON ASCENDING KEY SW-R USING F1 GIVING F2.
           MERGE MW ON ASCENDING KEY MW-R USING F1 F2 GIVING F3.
           DISPLAY "OK".
           STOP RUN.
