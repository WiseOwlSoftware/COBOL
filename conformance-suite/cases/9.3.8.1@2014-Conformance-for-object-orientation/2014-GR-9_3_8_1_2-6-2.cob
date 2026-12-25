      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1_2-6-2
      *> rules: [2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6,
      *>    GR-9.3.8.2.3-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: 2014-GR-9_3_8_1_2-6-2-control
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 GR6b: "Comma picture symbols match if and only
      *> if the DECIMAL-POINT IS COMMA clause is in effect for both or
      *> for neither of these interfaces." The two pictures are alike,
      *> and the clause stands in the class of the overridden method
      *> alone. The control has it in both.
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC ZZ9,99.
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SB INHERITS FROM BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC ZZ9,99.
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
