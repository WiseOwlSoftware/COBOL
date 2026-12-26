      *>--- conformance-case
      *> id: pb7198_report_file_value_of_85
      *> rules: [1985-FMT-XIII.3.2.2, 1985-FMT-X.4.2.2]
      *> accept: [85]
      *> requires: [A.3-27, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7198: the file description entry of a report file
      *> (§1985:XIII.3.2.2) with its VALUE OF clause in each form, and
      *> CODE-SET with and without IS: "implementor-name-1 IS
      *> literal-1" (IS written), "implementor-name-1 literal-1" (IS
      *> a word of the format that need not be written), "implementor-
      *> name-1 IS data-name-1", and CODE-SET IS or CODE-SET alone.
      *> §1985:XIII.3.2.3 SR2 (cite.py: OK): "The clauses which follow
      *> file-name-1 may appear in any order." The three files below
      *> write VALUE OF, CODE-SET and REPORT in the order the format prints
      *> them (the first three) and in the reverse order (the fourth);
      *> SUITE-LABEL-ITEM stands for the implementor-name, and the first
      *> file has a second pair, of another one (SUITE-LABEL-ITEM-2).
      *> Derivation. Each of the four files is opened for output,
      *> its report initiated, one detail group generated, the report
      *> terminated, and the file closed. §1985:VII.1.3.5 GRL2.1a
      *> (cite.py: OK): "I-O Status = 00. The input-output statement is
      *> successfully executed and no further information is available
      *> concerning the input-output operation." OPEN OUTPUT and CLOSE
      *> without NO REWIND, REEL, UNIT or FOR REMOVAL end with 00, so
      *> each status shown is 00.
      *> Fails to translate if a form of the clause is refused; or with
      *> another I-O status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7198VO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "pb7198a.rpt"
               FILE STATUS IS ST1.
           SELECT PRT2 ASSIGN TO "pb7198b.rpt"
               FILE STATUS IS ST2.
           SELECT PRT3 ASSIGN TO "pb7198c.rpt"
               FILE STATUS IS ST3.
           SELECT PRT4 ASSIGN TO "pb7198d.rpt"
               FILE STATUS IS ST4.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1
           VALUE OF SUITE-LABEL-ITEM IS "pb7198a.rpt"
               SUITE-LABEL-ITEM-2 IS "01"
           CODE-SET IS ALPH
           REPORT IS R1.
       FD  PRT2
           VALUE OF SUITE-LABEL-ITEM IS FNAME
           CODE-SET ALPH
           REPORTS ARE R2.
       FD  PRT3
           VALUE OF SUITE-LABEL-ITEM "pb7198c.rpt"
           REPORT R3.
       FD  PRT4
           REPORT IS R4
           CODE-SET IS ALPH
           VALUE OF SUITE-LABEL-ITEM IS "pb7198d.rpt".
       WORKING-STORAGE SECTION.
       01  FNAME PIC X(11) VALUE "pb7198b.rpt".
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       RD  R3.
       01  D3 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       RD  R4.
       01  D4 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT1.
           DISPLAY "O1 " ST1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT1.
           DISPLAY "C1 " ST1.
           OPEN OUTPUT PRT2.
           DISPLAY "O2 " ST2.
           INITIATE R2.
           GENERATE D2.
           TERMINATE R2.
           CLOSE PRT2.
           DISPLAY "C2 " ST2.
           OPEN OUTPUT PRT3.
           DISPLAY "O3 " ST3.
           INITIATE R3.
           GENERATE D3.
           TERMINATE R3.
           CLOSE PRT3.
           DISPLAY "C3 " ST3.
           OPEN OUTPUT PRT4.
           DISPLAY "O4 " ST4.
           INITIATE R4.
           GENERATE D4.
           TERMINATE R4.
           CLOSE PRT4.
           DISPLAY "C4 " ST4.
           STOP RUN.
