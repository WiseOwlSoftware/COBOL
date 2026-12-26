      *>--- conformance-case
      *> id: 2002-GR-8_4_2_2_3-1-2
      *> rules: [2002-GR-8.4.2.2.3-1, 2014-GR-8.4.2.2.3-1,
      *>    2014-GR-8.4.2.2.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.3 GR1 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.4.2.2.3 GR1: with function-prototype-name-1 the
      *> temporary data item has the description, class and category
      *> of the RETURNING item. FEDIT returns a numeric-edited item,
      *> FDEC a numeric item with two decimals, FALN an alphanumeric.
      *> The MOVE of the result of FEDIT to the numeric item W is
      *> de-edited, 5.50, because the category of the result is
      *> numeric-edited; it fails if the result is an alphanumeric item
      *> that holds the same characters.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FEDIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC $ZZ9.99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 5.5 TO R
           GOBACK.
       END FUNCTION FEDIT.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FDEC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9V99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1.25 TO R
           GOBACK.
       END FUNCTION FDEC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FALN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "AB" TO R
           GOBACK.
       END FUNCTION FALN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1UDF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FEDIT
           FUNCTION FDEC
           FUNCTION FALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X10 PIC X(10).
       01 W PIC 9V99.
       01 WE PIC Z9.99.
       PROCEDURE DIVISION.
           MOVE FUNCTION FEDIT TO X10
           DISPLAY "[" X10 "]"
           MOVE FUNCTION FEDIT TO W
           MOVE W TO WE
           DISPLAY "[" WE "]"
           COMPUTE W = FUNCTION FDEC * 2
           MOVE W TO WE
           DISPLAY "[" WE "]"
           MOVE FUNCTION FALN TO X10
           DISPLAY "[" X10 "]"
           STOP RUN.
       END PROGRAM GR1UDF.
