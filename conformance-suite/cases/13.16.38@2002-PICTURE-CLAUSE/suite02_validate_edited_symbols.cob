      *>--- conformance-case
      *> id: suite02_validate_edited_symbols
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR14 and
      *> §2002:13.16.38.3 GR14, the checks of the format validation
      *> stage. The symbol E is checked "to contain the character
      *> 'E'". The symbols DB are checked for a valid sign, DB or
      *> two spaces. The symbol Z at the rightmost digit position
      *> after the decimal point holds a space, and the symbol * an
      *> asterisk, only when "the content of the data item is
      *> zero", and "a numeric character in the range 0 through 9
      *> otherwise". A symbol N holds any character of the national
      *> set.
      *> The first two contents are valid in every item, the third
      *> one in none but the national one: F for E, CR for DB, and
      *> a value of 1 with a space and one of 5 with an asterisk in
      *> the rightmost digit position. A compiler that checks no format prints periods
      *> in the third line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02VES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  F-E  PIC 9.9E+9.
           05  F-DB PIC 99DB.
           05  F-Z  PIC ZZVZ.
           05  F-A  PIC **.*.
           05  F-N  PIC N(2).
       01  R-X REDEFINES R PIC X(17).
       01  ST.
           05  S-E PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR F-E
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR F-E.
           05  S-DB PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR F-DB
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR F-DB.
           05  S-Z PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR F-Z
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR F-Z.
           05  S-A PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR F-A
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR F-A.
           05  S-N PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR F-N
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR F-N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"AB" TO F-N
           MOVE "1.5E+212DB 12*1.2" TO R-X
           PERFORM CHECK-P
           MOVE "1.5E-212     **.*" TO R-X
           PERFORM CHECK-P
           MOVE "1.5F+212CR 1 *5.*" TO R-X
           PERFORM CHECK-P
           STOP RUN.
       CHECK-P.
           MOVE ALL "?" TO ST
           VALIDATE R
           DISPLAY ST.
