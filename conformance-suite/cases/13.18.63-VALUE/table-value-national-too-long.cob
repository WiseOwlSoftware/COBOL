      *>--- conformance-case
      *> id: table-value-national-too-long
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-table-and-condition-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR5 (all formats): "National literals in the
      *> VALUE clause of an elementary item shall not exceed the size
      *> indicated by an explicit PICTURE clause."
      *> Here format 2: the literal has four characters, an element of
      *> T2 three. Fails if the size is checked in format 1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABVNTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T1 PIC S9 OCCURS 2 VALUES +5 FROM (1).
       01  C1 PIC S9 VALUE 5.
           88  C1-5 VALUE +5.
       01  G2.
<<         05  T2 PIC N(3) OCCURS 2 VALUES N"ABCD" FROM (1).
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
