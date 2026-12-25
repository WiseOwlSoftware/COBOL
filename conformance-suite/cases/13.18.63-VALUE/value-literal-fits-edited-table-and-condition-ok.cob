      *>--- conformance-case
      *> id: value-literal-fits-edited-table-and-condition-ok
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of value-national-literal-edited-table and
      *> value-national-literal-edited-condition: the literals are
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05 T1 PIC ZZ9 USAGE DISPLAY OCCURS 2 VALUES "  1" FROM (1).
       01  C1 PIC ZZ9 USAGE DISPLAY VALUE "  1".
           88  C1-1 VALUE "  1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" T1 (1) "][" T1 (2) "]".
           IF C1-1 DISPLAY "CONDITION 1".
           STOP RUN.
