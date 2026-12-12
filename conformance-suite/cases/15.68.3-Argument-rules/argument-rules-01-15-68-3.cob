      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5721-test-numval-c-category-rules-2014
      *> rules: [AR-15.68.3-1, AR-15.68.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5721 - §2014:15.87.2 AR1 (cite.py --check: OK): "The argument rules for the TEST-NUMVAL-C function are the
      *> same as those specified in 15.63, NUMVAL-C function, Arguments", and §2023:15.94.3 AR1 imports §2023:15.68.3 the same way.
      *> So from 2014 argument-1 shall be of CATEGORY alphanumeric or national (NE is numeric-edited: COBOL1627) and
      *> argument-2 shall hold no digit (the literal "U1": COBOL1627). COBOL-2002 asks only the class
      *> (pb5721-test-numval-c-class-rules-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5721N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE  PIC $$9.99.
       01 T   PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO NE
           MOVE FUNCTION TEST-NUMVAL-C(NE) TO T
           MOVE FUNCTION TEST-NUMVAL-C("U1 12.5" "U1") TO T
           STOP RUN.
      *>--- test
      *> id: pb5161-numval-c-currency-content
      *> rules: [AR-15.68.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5161 - from COBOL-2002 NUMVAL-C's argument-2 may not
      *> hold a period.
      *>
      *> §2023:15.68.3 AR2 (cite.py --check): argument-2 "shall not
      *> contain any of the digits 0 through 9; the characters '*',
      *> '+', '–', ',' , or '.'; or the two consecutive letters 'CR'
      *> or 'DB'"; the 2002 text words it the same. The literal "Fr."
      *> holds a period, so the program is refused (COBOL1627) at
      *> 2002, 2014 and 2023. The 1989 module has no such rule and
      *> the same reference is 12.50 there
      *> (pb5161_numval_c_currency_content_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5161B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(5)V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-N = FUNCTION NUMVAL-C ("Fr.12.50" "Fr.").
           STOP RUN.
