      *>--- conformance-case
      *> id: value-national-literal-edited-condition
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4]
      *> flag: {kind: syntax, at: {from: 2014}, conflict: "the
      *>    item, of class alphanumeric, and its national literal"}
      *> control: value-literal-fits-edited-table-and-condition-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR7: "If the item is of category
      *> numeric-edited and the literal is of class alphanumeric or
      *> national, the class of the literal shall conform to that of
      *> the data item". At 2014 the item is of class alphanumeric, and
      *> §2014:13.18.63.2 SR4 asks for alphanumeric literals. The item
      *> has USAGE DISPLAY, the literal is national. The rule is one of
      *> all formats.
      *> Here format 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05 T1 PIC ZZ9 USAGE DISPLAY OCCURS 2 VALUES "  1" FROM (1).
<<     01  C1 PIC ZZ9 USAGE DISPLAY VALUE "  1".
<<         88  C1-1 VALUE N"  1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" T1 (1) "][" T1 (2) "]".
           IF C1-1 DISPLAY "CONDITION 1".
           STOP RUN.
