      *>--- conformance-case
      *> id: pb7608-control-synonym-below-2002
      *> rules: [FMT-13.18.16.2, SR-13.18.16.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7608 - ANSI X3.23-1985 XIII.3.7.2 prints the CONTROL
      *> clause's keyword as the brace {CONTROL IS | CONTROLS ARE}, and
      *> XIII.3.7.3 gives no synonym rule, so CONTROLS IS is in no
      *> alternative of the COBOL-85 format. ISO/IEC 1989:2002 13.16.15.2
      *> SR1 ("CONTROL and CONTROLS are synonyms", written interchangeably
      *> by 5.2.1) makes it legal from 2002
      *> (conformance:cases/13.18.35-LINE/pb7608-report-synonym-spellings),
      *> so at --std 85 the clause is refused by name, the edition
      *> diagnostic COBOL0900 naming its introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7608CB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7608cb.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-C.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC X     VALUE "K".
       REPORT SECTION.
       RD  R-C CONTROLS IS WS-K.
       01  DET1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-C.
           GENERATE DET1.
           TERMINATE R-C.
           CLOSE PRT.
           STOP RUN.
