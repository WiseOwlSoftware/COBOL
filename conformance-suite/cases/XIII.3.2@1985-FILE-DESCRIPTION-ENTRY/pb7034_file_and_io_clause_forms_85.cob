      *>--- conformance-case
      *> id: pb7034_file_and_io_clause_forms_85
      *> rules: [1985-FMT-XIII.3.2.2, 1985-FMT-XIII.2.3.2,
      *>    1985-FMT-XIII.2.4.2, 1985-FMT-XIII.4.2.2,
      *>    1985-FMT-XIII.4.5.2, 1985-SR-IV.2.1.4-p2,
      *>    1985-SR-XIII.2.4.3-2]
      *> accept: [85]
      *> requires: [A.3-27, A.3-28, A.3-29, A.3-30, A.3-33, A.4.11, multiple-file-tape-removed-2002, padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> clause XIII.3.2.2 - the FD of a report file with BLOCK
      *> CONTAINS, RECORD CONTAINS and LABEL RECORD(S) in each form
      *> the format allows, CODE-SET, and REPORT IS, REPORTS ARE or
      *> REPORT; clause XIII.2.3.2 - SELECT with RESERVE (AREA, AREAS
      *> or neither), PADDING (CHARACTER and IS written or not),
      *> ORGANIZATION and ACCESS MODE; clause XIII.2.4.2 - SAME with
      *> and without AREA and FOR, and MULTIPLE FILE TAPE twice;
      *> clause XIII.4.5.2 - OPEN OUTPUT with and without WITH NO
      *> REWIND; clause XIII.4.2.2 - CLOSE with REEL or UNIT, FOR
      *> REMOVAL with and without FOR, WITH NO REWIND and WITH LOCK
      *> with and without WITH. Every clause is written in the order
      *> the formats print.
      *> DERIVATION. Each of nine report files is opened, its report
      *> initiated, generated and terminated, and closed; one file of
      *> a SAME clause is open at a time. OPEN OUTPUT succeeds with
      *> I-O status 00; OPEN with NO REWIND on a non-reel medium is
      *> successful with status 07 (clause VII.1.3.5 GRL2.1d) and with
      *> 00 on a single-reel one: the implementor decides the medium,
      *> so the test reads the first digit, 0. CLOSE succeeds with 00;
      *> with NO REWIND, REEL, UNIT or FOR REMOVAL it is successful
      *> with 07 or 00 (first digit 0) and, for REEL and UNIT, the
      *> file stays open (clause XIII.4.2.4 GR3), so the plain CLOSE
      *> that follows each of them closes it with 00. CLOSE WITH LOCK
      *> closes with 00.
      *> Fails to translate if a clause form of the formats is
      *> refused; or with another I-O status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "PB7034L1.RPT"
               RESERVE 2 AREAS
               FILE STATUS IS ST1.
           SELECT PRT2 ASSIGN TO "PB7034L2.RPT"
               RESERVE 2 AREA
               FILE STATUS IS ST2.
           SELECT PRT3 ASSIGN TO "PB7034L3.RPT"
               RESERVE 2
               FILE STATUS IS ST3.
           SELECT PRT4 ASSIGN TO "PB7034L4.RPT"
               PADDING CHARACTER IS PAD-C
               FILE STATUS IS ST4.
           SELECT PRT5 ASSIGN TO "PB7034L5.RPT"
               PADDING CHARACTER "*"
               FILE STATUS IS ST5.
           SELECT PRT6 ASSIGN TO "PB7034L6.RPT"
               PADDING PAD-C
               FILE STATUS IS ST6.
           SELECT PRT7 ASSIGN TO "PB7034L7.RPT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST7.
           SELECT PRT8 ASSIGN TO "PB7034L8.RPT"
               ORGANIZATION SEQUENTIAL
               ACCESS MODE SEQUENTIAL
               FILE STATUS IS ST8.
           SELECT PRT9 ASSIGN TO "PB7034L9.RPT"
               SEQUENTIAL
               FILE STATUS IS ST9.
       I-O-CONTROL.
           SAME PRT1 PRT2
           SAME AREA FOR PRT3 PRT4
           SAME AREA PRT5 PRT6
           MULTIPLE FILE TAPE CONTAINS PRT7 POSITION 1 PRT8 POSITION 2
           MULTIPLE FILE TAPE CONTAINS PRT9.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1
           BLOCK CONTAINS 2 TO 4 CHARACTERS
           RECORD CONTAINS 10 TO 20 CHARACTERS
           LABEL RECORD IS STANDARD
           CODE-SET IS ALPH
           REPORT IS R1.
       FD  PRT2
           BLOCK 3 RECORDS
           RECORD 20
           LABEL RECORDS ARE OMITTED
           REPORTS ARE R2.
       FD  PRT3
           BLOCK CONTAINS 5 RECORDS
           RECORD CONTAINS 20 CHARACTERS
           LABEL RECORD STANDARD
           REPORT R3.
       FD  PRT4
           BLOCK 2 TO 4 CHARACTERS
           RECORD CONTAINS 10 TO 20
           LABEL RECORDS OMITTED
           REPORTS R4.
       FD  PRT5
           BLOCK CONTAINS 4
           RECORD 10 TO 20 CHARACTERS
           LABEL RECORDS ARE STANDARD
           REPORT IS R5.
       FD  PRT6
           BLOCK 2 TO 4 RECORDS
           RECORD 10 TO 20
           LABEL RECORD IS OMITTED
           REPORTS ARE R6.
       FD  PRT7
           REPORT R7.
       FD  PRT8
           REPORT IS R8.
       FD  PRT9
           REPORTS R9.
       WORKING-STORAGE SECTION.
       01  PAD-C PIC X VALUE "*".
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       01  ST5 PIC XX.
       01  ST6 PIC XX.
       01  ST7 PIC XX.
       01  ST8 PIC XX.
       01  ST9 PIC XX.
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
       RD  R5.
       01  D5 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       RD  R6.
       01  D6 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       RD  R7.
       01  D7 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       RD  R8.
       01  D8 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "x".
       RD  R9.
       01  D9 TYPE DETAIL LINE PLUS 1.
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
           OPEN OUTPUT PRT2 WITH NO REWIND.
           DISPLAY "O2 " ST2(1:1).
           INITIATE R2.
           GENERATE D2.
           TERMINATE R2.
           CLOSE PRT2 NO REWIND.
           DISPLAY "C2 " ST2(1:1).
           OPEN OUTPUT PRT3.
           DISPLAY "O3 " ST3.
           INITIATE R3.
           GENERATE D3.
           TERMINATE R3.
           CLOSE PRT3 LOCK.
           DISPLAY "C3 " ST3.
           OPEN OUTPUT PRT4.
           DISPLAY "O4 " ST4.
           INITIATE R4.
           GENERATE D4.
           TERMINATE R4.
           CLOSE PRT4 UNIT REMOVAL.
           DISPLAY "C4 " ST4(1:1).
           CLOSE PRT4.
           DISPLAY "D4 " ST4.
           OPEN OUTPUT PRT5 NO REWIND.
           DISPLAY "O5 " ST5(1:1).
           INITIATE R5.
           GENERATE D5.
           TERMINATE R5.
           CLOSE PRT5 WITH NO REWIND.
           DISPLAY "C5 " ST5(1:1).
           OPEN OUTPUT PRT6.
           DISPLAY "O6 " ST6.
           INITIATE R6.
           GENERATE D6.
           TERMINATE R6.
           CLOSE PRT6 WITH LOCK.
           DISPLAY "C6 " ST6.
           OPEN OUTPUT PRT7.
           DISPLAY "O7 " ST7.
           INITIATE R7.
           GENERATE D7.
           TERMINATE R7.
           CLOSE PRT7 REEL FOR REMOVAL.
           DISPLAY "C7 " ST7(1:1).
           CLOSE PRT7.
           DISPLAY "D7 " ST7.
           OPEN OUTPUT PRT8.
           DISPLAY "O8 " ST8.
           INITIATE R8.
           GENERATE D8.
           TERMINATE R8.
           CLOSE PRT8 UNIT.
           DISPLAY "C8 " ST8(1:1).
           CLOSE PRT8.
           DISPLAY "D8 " ST8.
           OPEN OUTPUT PRT9.
           DISPLAY "O9 " ST9.
           INITIATE R9.
           GENERATE D9.
           TERMINATE R9.
           CLOSE PRT9 REEL.
           DISPLAY "C9 " ST9(1:1).
           CLOSE PRT9.
           DISPLAY "D9 " ST9.
           STOP RUN.
