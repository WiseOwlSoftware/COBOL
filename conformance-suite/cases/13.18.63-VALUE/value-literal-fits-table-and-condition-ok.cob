      *>--- conformance-case
      *> id: value-literal-fits-table-and-condition-ok
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3, SR-13.18.63.3-5,
      *>    2014-SR-13.18.63.2-5, 2002-SR-13.16.61.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the four tests value-signed-literal-unsigned-
      *> and value-alphanumeric-literal-national- of a table and of a
      *> condition-name: a signed literal for a signed item and a
      *> national one for a national item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T1 PIC S9 OCCURS 2 VALUES +5 FROM (1).
       01  C1 PIC S9 VALUE 5.
           88  C1-5 VALUE +5.
       01  G2.
           05  T2 PIC N(3) OCCURS 2 VALUES N"ABC" FROM (1).
       01  C2 PIC N(3) VALUE N"ABC".
           88  C2-ABC VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF T1 (1) = 5 AND T1 (2) = 5 DISPLAY "TABLE 5".
           IF C1-5 DISPLAY "CONDITION 5".
           IF T2 (1) = N"ABC" AND T2 (2) = N"ABC"
               DISPLAY "TABLE ABC".
           IF C2-ABC DISPLAY "CONDITION ABC".
           STOP RUN.
