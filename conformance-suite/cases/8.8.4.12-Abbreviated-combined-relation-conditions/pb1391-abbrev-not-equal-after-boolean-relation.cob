      *>--- conformance-case
      *> id: pb1391-abbrev-not-equal-after-boolean-relation
      *> rules: [2002-SR-8.8.4.2.4.2-1, 2014-SR-8.8.4.2.4.2-1,
      *>    SR-8.8.4.12.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1391-abbrev-not-equal-after-boolean-relation-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.12.3 SR1 (§2002:8.8.4.2.4.2 SR1,
      *> §2014:8.8.4.2.4.2 SR1): "Relation-condition-1 shall not be a
      *> boolean relation condition." B1 = B2 compares two boolean
      *> items, so it is one (§2023:8.8.4.2.1), and no abbreviated
      *> relation may follow it. Fails if only a relation with a
      *> boolean operator is taken for a boolean relation condition,
      *> and NOT = B3 is read as B1 NOT = B3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLABB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1 VALUE B"0".
       01  B2 PIC 1 VALUE B"1".
       01  B3 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF B1 = B2 OR NOT = B3
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
