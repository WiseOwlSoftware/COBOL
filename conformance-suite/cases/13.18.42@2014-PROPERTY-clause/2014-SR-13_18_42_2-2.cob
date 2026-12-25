      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-2
      *> rules: [2014-SR-13.18.42.2-2, 2002-SR-13.16.40.2-2,
      *>    SR-13.18.42.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_42_2-2-legal
      *> source-format: fixed
      *>---
      *> §2014:13.18.42.2 SR2 (§2002:13.16.40.2 SR2, §2023:13.18.42.3
      *> SR2): "The PROPERTY clause shall not be specified for data
      *> items subject to an OCCURS clause." E has the OCCURS clause
      *> in its own entry. Fails if OCCURS is looked for only in the
      *> groups above the item.
       IDENTIFICATION DIVISION.
       CLASS-ID. PC2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
<<        05 E PIC 9 OCCURS 3 PROPERTY.
       END OBJECT.
       END CLASS PC2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PC2CONT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM PC2CONT.
