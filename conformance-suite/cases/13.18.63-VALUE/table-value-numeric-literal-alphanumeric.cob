      *>--- conformance-case
      *> id: table-value-numeric-literal-alphanumeric
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table-value-alphanumeric-literal
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR4: for an item of class alphanumeric
      *> "literals in the VALUE clause shall be alphanumeric literals".
      *> The rule is one of all formats but the content validation;
      *> here the clause has the table format and a numeric literal.
      *> A compiler that checks the category of the literal in the
      *> first format only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABVNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05  X PIC X(2) OCCURS 2 VALUES 12 FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X (1) X (2)
           STOP RUN.
