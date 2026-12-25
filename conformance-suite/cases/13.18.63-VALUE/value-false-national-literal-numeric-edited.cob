      *>--- conformance-case
      *> id: value-false-national-literal-numeric-edited
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-false-literal-of-the-class-of-the-item-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR7: "If the item is of category
      *> numeric-edited and the literal is of class alphanumeric or
      *> national, the class of the literal shall conform to that of
      *> the data item". The class of a numeric-edited item of usage
      *> display is alphanumeric (§2023:8.5.2.1). In 2002 and 2014 the
      *> rule for an item of class alphanumeric says it: "literals in
      *> the VALUE clause shall be alphanumeric literals"
      *> (§2002:13.16.61.2 SR4, §2014:13.18.63.2 SR4). The rule is one
      *> of all formats and of every literal of the clause.
      *> Literal-4, of the FALSE phrase, is national. A compiler that
      *> checks literal-2 and literal-3 alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC ZZ9 USAGE DISPLAY VALUE " 10".
<<         88  E-TEN VALUE " 10" WHEN SET TO FALSE N" 20".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
