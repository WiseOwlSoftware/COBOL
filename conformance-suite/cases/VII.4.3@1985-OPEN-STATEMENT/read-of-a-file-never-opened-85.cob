      *>--- conformance-case
      *> id: read-of-a-file-never-opened-85
      *> rules: [1985-GR-VII.4.3.4-4]
      *> accept: [85]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR4: "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements."
      *> §1985:VII.1.3.5 GRL2.4f: "The execution of a READ statement is
      *> attempted on a file not open in the input or I-O mode" is the
      *> I-O status 47. The READ is the first statement of the program
      *> on F, which no OPEN has opened: its USE procedure shows 47 and
      *> ends the run unit, so what the implementor does after a
      *> critical status leaves nothing open. A run time that notes only
      *> the CLOSE of a file reads here and shows AT END, or ends the
      *> run unit without the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNEVOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDNEVOP.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE THE READ".
           READ F AT END DISPLAY "AT END".
           DISPLAY "UNREACHED".
           STOP RUN.
