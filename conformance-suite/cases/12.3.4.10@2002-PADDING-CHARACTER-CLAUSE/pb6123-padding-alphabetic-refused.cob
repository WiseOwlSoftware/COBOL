      *>--- conformance-case
      *> id: pb6123-padding-alphabetic-refused
      *> rules: [2002-SR-12.3.4.10.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6123 - the later twin of pb5871-padding-alphabetic-2002: the file control entry of COBOL-2014 and of COBOL-2023
      *>   has no PADDING CHARACTER clause (§2014:12.4.4.1, §2023:12.4.5.2), so the program is refused at both for the clause
      *>   itself, whatever the category of its operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6123P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb6123p.dat"
              ORGANIZATION IS SEQUENTIAL
              PADDING CHARACTER IS PD.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 PD PIC A VALUE "X".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
