      *>--- conformance-case
      *> id: l1-use-format3-names-sort-file
      *> rules: [SR-14.9.49.3-2, 2014-SR-14.9.45.2-2,
      *>     2002-SR-14.8.45.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-sort-merge-file-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR2: "File-name-1 or file-name-2 shall not be a
      *> sort or a merge file." The marked line breaks it: the second
      *> file-name-2 of EC-I-O is a sort file, a later one of the list.
      *> Fails if only the first is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE2B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1USE2BF1.dat".
           SELECT F2 ASSIGN TO "L1USE2BF2.dat".
           SELECT F3 ASSIGN TO "L1USE2BF3.dat".
           SELECT SW ASSIGN TO "L1USE2BSW.dat".
           SELECT MW ASSIGN TO "L1USE2BMW.dat".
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
<<     E2 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O FILE F3 FILE SW.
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
