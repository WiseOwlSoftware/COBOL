      *>--- conformance-case
      *> id: pb7726_conforming_twins
      *> rules: [2002-FMT-11.9.1, FMT-11.10.2, 2002-SR-12.2.6.2-17,
      *>     SR-12.3.7.3-17, 2002-SR-12.2.6.2-22, SR-12.3.7.3-26,
      *>     2002-FMT-8.8.4.1.6.1, SR-8.8.4.7.3-1, 2002-FMT-13.16.12.1,
      *>     FMT-13.18.12.2, 2014-SR-12.3.6.2-17]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The conforming twin of the pb7726 refusals: INITIAL alone, a
      *> CLASS over an alphabet of its own class, a PICTURE SYMBOL of
      *> one character, a sign condition on a numeric item, and a CODE
      *> clause that names an item. N is 5, so it is positive; A holds
      *> a member of the class; 5 under PIC U99 with the currency
      *> string EUR is EUR05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726Z IS INITIAL PROGRAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LETTER-SET FOR ALPHANUMERIC IS NATIVE
           CLASS LETTER-A IS "A" IN LETTER-SET
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "pb7726r.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  RPT-CODE PIC XX VALUE "AB".
       01  N PIC S99 VALUE 5.
       01  A PIC X VALUE "A".
       01  E PIC U99.
       REPORT SECTION.
       RD  RPT CODE IS RPT-CODE.
       01  LN TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF N IS POSITIVE
               DISPLAY "POSITIVE"
           END-IF.
           IF A IS LETTER-A
               DISPLAY "LETTER"
           END-IF.
           MOVE N TO E.
           DISPLAY E.
           STOP RUN.
