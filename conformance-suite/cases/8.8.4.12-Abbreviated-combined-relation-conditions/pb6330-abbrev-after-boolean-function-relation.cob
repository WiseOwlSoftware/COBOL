      *>--- conformance-case
      *> id: pb6330-abbrev-after-boolean-function-relation
      *> rules: [SR-8.8.4.12.3-1, 2014-SR-8.8.4.2.4.2-1]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.12.3 SR1: "Relation-condition-1 shall not be a
      *> boolean relation condition." §2023:8.8.4.2.1: "A relation
      *> condition involving operands of class boolean is a boolean
      *> relation condition". BOOLEAN-OF-INTEGER returns a boolean
      *> value (§2023:15.13.1), so the relation on lines 19-20 is a
      *> boolean relation and the abbreviation OR = on line 21 is
      *> refused (COBOL2723). It fails when the abbreviation is
      *> accepted: the binder asked its own operand classifier, which
      *> had no arm for a function result, and the relation was not
      *> taken for a boolean one (kb/Work PB6330).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6330A.
       PROCEDURE DIVISION.
           IF FUNCTION BOOLEAN-OF-INTEGER(1, 1)
              = FUNCTION BOOLEAN-OF-INTEGER(0, 1)
              OR = FUNCTION BOOLEAN-OF-INTEGER(1, 1)
              DISPLAY "T" END-IF.
           STOP RUN.
