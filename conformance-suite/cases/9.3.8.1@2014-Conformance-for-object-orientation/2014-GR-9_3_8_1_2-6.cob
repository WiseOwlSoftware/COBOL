      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1_2-6
      *> rules: [2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6,
      *>    GR-9.3.8.2.3-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: 2014-GR-9_3_8_1_2-6-control
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 GR6a: "Currency symbols match if and only if
      *> the corresponding currency strings are the same." The two
      *> pictures are alike, and $ stands for EUR in the class of the
      *> overridden method and for GBP in that of the one that overrides
      *> it, on whose paragraph the mark stands. The control has EUR in
      *> both.
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $$9.
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SB INHERITS FROM BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $$9.
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
