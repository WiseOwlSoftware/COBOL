      *>--- conformance-case
      *> id: pb7199_report_fd_varying_85
      *> rules: [1985-FMT-X.4.2.2, 2014-FMT-13.4.4.1,
      *>    2014-FMT-13.18.46.1, 2014-FMT-13.18.43.1,
      *>    2002-FMT-13.16.41.1, 1985-FMT-XIII.3.3.2, 2002-FMT-13.3.4.1,
      *>    FMT-13.18.43.2, FMT-13.18.46.2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.2 prints the file description entry of a report
      *> file (format 3, REPORT IS or REPORTS ARE) with the RECORD
      *> clause in its three forms. Its second form is RECORD IS
      *> VARYING IN SIZE, with the words IS, IN, SIZE, FROM, ON and
      *> CHARACTERS optional, the bracket FROM integer, TO integer
      *> CHARACTERS optional as a whole and each of its two parts
      *> optional, and DEPENDING ON data-name optional. Each FD below
      *> writes one of these forms: all of its words (PRT1), none of
      *> its optional words (PRT2), FROM and TO without CHARACTERS
      *> (PRT3), FROM alone with CHARACTERS (PRT4), the bracket and
      *> DEPENDING ON left out (PRT5), IN written and SIZE left out
      *> (PRT6) and the integer alone before TO, with IN and SIZE
      *> written (PRT7).
      *> Each report file is opened for output, its report is
      *> initiated, generated and terminated, and the file is closed.
      *> The report writer logical record of the file is the
      *> implementor's (§1985:XIII.3.2.4 GR2), so the test reads no
      *> record length and no status of GENERATE; the outcome the
      *> rules decide is that OPEN OUTPUT and CLOSE are successful
      *> with I-O status 00 (§1985:VII.1.3.5 GRL2.1a).
      *> The legs fail if an FD form is refused or an I-O status is
      *> not 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7199-VR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "PB7199V1.RPT"
               FILE STATUS IS ST1.
           SELECT PRT2 ASSIGN TO "PB7199V2.RPT"
               FILE STATUS IS ST2.
           SELECT PRT3 ASSIGN TO "PB7199V3.RPT"
               FILE STATUS IS ST3.
           SELECT PRT4 ASSIGN TO "PB7199V4.RPT"
               FILE STATUS IS ST4.
           SELECT PRT5 ASSIGN TO "PB7199V5.RPT"
               FILE STATUS IS ST5.
           SELECT PRT6 ASSIGN TO "PB7199V6.RPT"
               FILE STATUS IS ST6.
           SELECT PRT7 ASSIGN TO "PB7199V7.RPT"
               FILE STATUS IS ST7.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1
           RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
               DEPENDING ON ON1
           REPORT IS R1.
       FD  PRT2
           RECORD VARYING SIZE 1 TO 200
               DEPENDING ON2
           REPORTS R2.
       FD  PRT3
           RECORD IS VARYING IN SIZE FROM 1 TO 200
               DEPENDING ON ON3
           REPORTS ARE R3.
       FD  PRT4
           RECORD IS VARYING FROM 1 CHARACTERS
               DEPENDING ON ON4
           REPORT R4.
       FD  PRT5
           RECORD IS VARYING IN SIZE
           REPORT IS R5.
       FD  PRT6
           RECORD VARYING IN 1 TO 200 CHARACTERS
               DEPENDING ON ON6
           REPORT IS R6.
       FD  PRT7
           RECORD IS VARYING IN SIZE 1 TO 200 CHARACTERS
               DEPENDING ON ON7
           REPORT IS R7.
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       01  ST5 PIC XX.
       01  ST6 PIC XX.
       01  ST7 PIC XX.
       01  ON1 PIC 9(3) VALUE 1.
       01  ON2 PIC 9(3) VALUE 1.
       01  ON3 PIC 9(3) VALUE 1.
       01  ON4 PIC 9(3) VALUE 1.
       01  ON6 PIC 9(3) VALUE 1.
       01  ON7 PIC 9(3) VALUE 1.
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
           OPEN OUTPUT PRT5.
           DISPLAY "O5 " ST5.
           INITIATE R5.
           GENERATE D5.
           TERMINATE R5.
           CLOSE PRT5.
           DISPLAY "C5 " ST5.
           OPEN OUTPUT PRT6.
           DISPLAY "O6 " ST6.
           INITIATE R6.
           GENERATE D6.
           TERMINATE R6.
           CLOSE PRT6.
           DISPLAY "C6 " ST6.
           OPEN OUTPUT PRT7.
           DISPLAY "O7 " ST7.
           INITIATE R7.
           GENERATE D7.
           TERMINATE R7.
           CLOSE PRT7.
           DISPLAY "C7 " ST7.
           STOP RUN.
