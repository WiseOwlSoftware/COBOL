      *>--- conformance-case
      *> id: pb7034_report_files_open_close_use_85
      *> rules: [1985-FMT-XIII.3.2.2, 1985-SR-XIII.3.2.3-4,
      *>     1985-SR-XIII.3.2.3-5, 1985-SR-XIII.4.5.3-1,
      *>     1985-GR-XIII.4.5.4-16, 1985-SR-XIII.4.8.3-1,
      *>     1985-GR-XIII.4.8.4-3, 1985-FMT-XIII.4.8.2,
      *>    1985-SR-XIII.3.3.3-3, 1985-GR-XIII.3.3.4-2, 1985-FMT-XIII.4.5.2]
      *> accept: [85]
      *> requires: [A.3-27, A.3-28, A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.2.3 SR4 - no record description entry follows
      *> the file description entry of a report file; SR5 - the file
      *> is named in the Procedure Division only by USE, CLOSE and
      *> OPEN OUTPUT or EXTEND; §1985:XIII.4.5.3 SR1 - OPEN of a
      *> report file has only the OUTPUT or the EXTEND phrase;
      *> §1985:XIII.4.5.4 GR16 - OPEN updates the I-O status;
      *> §1985:XIII.4.8.3 SR1 - a USE statement follows a section
      *> header in the declaratives, in a sentence by itself;
      *> §1985:XIII.4.8.4 GR3 - a procedure-name of a USE procedure is
      *> referenced from a nondeclarative procedure only by PERFORM.
      *> DERIVATION. Three report files (PRT1, PRT2, PRT3), each with
      *> a REPORT clause and no record entry, the FD clauses written
      *> in the order the format does not use (§1985:XIII.3.2.3 SR2).
      *> OPEN OUTPUT PRT1 PRT2 succeeds, so both I-O statuses read 00
      *> (GR16). PERFORM D-PARA runs the USE procedure's paragraph:
      *> its DISPLAY is the first line of the USE procedure's text,
      *> shown once (§1985:XIII.4.8.4 GR3 allows PERFORM). CLOSE PRT2
      *> UNIT on a non-reel medium succeeds and leaves the file open
      *> (§1985:XIII.4.2.4 GR3) with a successful I-O status: 07 on a
      *> non-reel/unit medium (§1985:VII.1.3.5 GRL2.1d), 00 on a
      *> single-reel/unit one, which the implementor decides, so the
      *> test reads the status class only (first digit 0); CLOSE PRT1
      *> PRT2 then closes both, status 00 00.
      *> OPEN EXTEND PRT1 succeeds, status 00. The statuses of the
      *> USE-covered PRT1 stay 00 throughout, so the declaratives'
      *> other procedures never run. Each leg fails if the FD clause
      *> set, the USE forms or the OUTPUT/EXTEND phrases are refused,
      *> or a status is not 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "PB7034A1.RPT"
               FILE STATUS IS ST1.
           SELECT PRT2 ASSIGN TO "PB7034A2.RPT"
               FILE STATUS IS ST2.
           SELECT PRT3 ASSIGN TO "PB7034A3.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1
           REPORT IS R1
           BLOCK CONTAINS 2 TO 4 CHARACTERS
           RECORD CONTAINS 10 TO 20 CHARACTERS
           LABEL RECORD IS STANDARD
           CODE-SET IS ALPH.
       FD  PRT2 BLOCK CONTAINS 3 RECORDS
           RECORD CONTAINS 20 CHARACTERS
           LABEL RECORDS ARE OMITTED
           REPORTS ARE R2.
       FD  PRT3 REPORT R3.
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.

       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "AA".
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "BB".
       RD  R3.
       01  D3 TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "CC".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON PRT1.
       D-PARA.
           DISPLAY "USE PARA".
       E-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE OUTPUT.
       E-PARA.
           DISPLAY "OUTPUT USE RAN".
       F-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE EXTEND.
       F-PARA.
           DISPLAY "EXTEND USE RAN".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT PRT1 PRT2.
           DISPLAY "OPEN " ST1 " " ST2.
           PERFORM D-PARA.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT2 UNIT.
           DISPLAY "CLOSE UNIT " ST2(1:1).
           CLOSE PRT1 PRT2.
           DISPLAY "CLOSE " ST1 " " ST2.
           OPEN EXTEND PRT1.
           DISPLAY "EXTEND " ST1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT1.
           STOP RUN.
