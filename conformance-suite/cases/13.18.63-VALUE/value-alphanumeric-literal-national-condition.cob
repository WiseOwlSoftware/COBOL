      *>--- conformance-case
      *> id: value-alphanumeric-literal-national-condition
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-table-and-condition-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR5 and §2014:13.18.63.2 SR5: "If the item is
      *> of class national, literals in the VALUE clause shall be
      *> national literals." §2023:13.18.63.3 SR5 says it of the
      *> categories. The rule is one of all formats.
      *> Here format 3: the conditional variable C2 is national and the
      *> literal is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VA4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T1 PIC S9 OCCURS 2 VALUES +5 FROM (1).
       01  C1 PIC S9 VALUE 5.
           88  C1-5 VALUE +5.
       01  G2.
           05  T2 PIC N(3) OCCURS 2 VALUES N"ABC" FROM (1).
       01  C2 PIC N(3) VALUE N"ABC".
<<         88  C2-ABC VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF T1 (1) = 5 AND T1 (2) = 5 DISPLAY "TABLE 5".
           IF C1-5 DISPLAY "CONDITION 5".
           IF T2 (1) = N"ABC" AND T2 (2) = N"ABC"
               DISPLAY "TABLE ABC".
           IF C2-ABC DISPLAY "CONDITION ABC".
           STOP RUN.
