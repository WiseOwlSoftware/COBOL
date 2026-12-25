      *>--- conformance-case
      *> id: redefines_names_a_table_element
      *> rules: [2002-SR-8.4.1.2.2-5, 2014-SR-8.4.1.2.2-5,
      *>    SR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.2.2 SR5: "Each table element reference shall be
      *> subscripted except when such reference appears": b) "In a
      *> REDEFINES clause."
      *> A is subordinate to R OCCURS 2 and stands in the REDEFINES
      *> clause of B without a subscript. B (2) is the second pair of
      *> characters as a number, 34, and one more is 35.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "1234".
          05 R OCCURS 2 TIMES.
             10 A PIC X(2).
             10 B REDEFINES A PIC 99.
       01 S PIC 99.
       01 S-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 B (2) GIVING S
           MOVE S TO S-E
           DISPLAY S-E
           STOP RUN.
