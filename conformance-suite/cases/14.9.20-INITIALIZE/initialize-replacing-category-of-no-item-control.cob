      *>--- conformance-case
      *> id: initialize-replacing-category-of-no-item-control
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of initialize-replacing-category-of-no-item: S
      *> is a numeric item, so both categories of the REPLACING
      *> phrase have a valid MOVE statement. X, the one item, is
      *> alphanumeric and gets the P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INRCNIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "XYZ".
       01 S PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE X REPLACING ALPHANUMERIC BY "P" NUMERIC BY S.
           DISPLAY "[" X "]".
           STOP RUN.
