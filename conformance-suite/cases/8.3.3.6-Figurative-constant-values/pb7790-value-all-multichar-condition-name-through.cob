      *>--- conformance-case
      *> id: pb7790-value-all-multichar-condition-name-through
      *> rules: [2002-SR-8.3.1.2.5.2-3, 2014-SR-8.3.1.2.5.2-3,
      *>     SR-8.3.3.6.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7790_value_all_one_character_edited
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.5.2 SR3, §2014:8.3.1.2.5.2 SR3 and
      *> §2023:8.3.3.6.3 SR3: "If the length of literal-1 is greater
      *> than one, it is not permitted to be associated with a numeric
      *> or numeric-edited item."
      *> Both literals of a THROUGH phrase are compared with the
      *> conditional variable; here only the second is longer than one
      *> character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7790G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC ZZ99 VALUE "  01".
<<         88 C VALUE "0001" THROUGH ALL "12".
       PROCEDURE DIVISION.
       MAIN-P.
           IF C DISPLAY "Y" ELSE DISPLAY "N" END-IF.
           STOP RUN.
