      *>--- conformance-case
      *> id: use-sort-merge-file-refusal-control
      *> rules: [SR-14.9.49.3-2, 2014-SR-14.9.45.2-2,
      *>     2002-SR-14.8.45.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal twin of a USE statement naming a sort file or a
      *> merge file (ISO 14.9.49.3 SR2): the USE statements name
      *> sequential files, one alone and two of EC-I-O.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4USMOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4USMOKF1.dat".
           SELECT F2 ASSIGN TO "C4USMOKF2.dat".
           SELECT F3 ASSIGN TO "C4USMOKF3.dat".
           SELECT SW ASSIGN TO "C4USMOKSW.dat".
           SELECT MW ASSIGN TO "C4USMOKMW.dat".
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
       E2 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O FILE F3 FILE F1.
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
