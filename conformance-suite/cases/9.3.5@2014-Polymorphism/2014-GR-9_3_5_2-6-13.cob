      *>--- conformance-case
      *> id: 2014-GR-9_3_5_2-6-13
      *> rules: [2014-GR-9.3.5.2-6, 2014-GR-9.3.8.1.2-6,
      *>    2002-GR-9.3.7.1.2-6, GR-9.3.8.2.3-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: 2014-GR-9_3_5_2-6-13-control
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 GR6: the "corresponding returning item has the
      *> same ANY LENGTH, BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN, and
      *> USAGE clauses". The method that overrides, on whose paragraph
      *> the mark stands, lacks the USAGE clause. The control has the
      *> same description in both.
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(3) USAGE PACKED-DECIMAL.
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
       01 P PIC S9(3).
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
