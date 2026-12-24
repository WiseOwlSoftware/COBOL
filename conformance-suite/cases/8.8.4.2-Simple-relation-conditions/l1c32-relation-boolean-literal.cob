      *>--- conformance-case
      *> id: l1c32-relation-boolean-literal
      *> rules: [SR-8.8.4.2.3-3, 2014-SR-8.8.4.1.1.2-3,
      *>    2002-SR-8.8.4.1.1.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: relation_literal_class_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.3 SR3 (§2002:8.8.4.1.1.2 SR3, §2014:8.8.4.1.1.2
      *> SR3): in format 1 of the relation condition "All literals
      *> shall be of class alphanumeric, national, or numeric." X1 is
      *> of class alphanumeric, so the marked relation is of format 1,
      *> for the operands of format 2 are boolean expressions; its
      *> literal is of class boolean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBC97B03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "1".
       01  B1 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF X1 = B"1"
               DISPLAY "ALPHANUMERIC"
           END-IF
           IF B1 = B"1"
               DISPLAY "BOOLEAN"
           END-IF
           STOP RUN.
