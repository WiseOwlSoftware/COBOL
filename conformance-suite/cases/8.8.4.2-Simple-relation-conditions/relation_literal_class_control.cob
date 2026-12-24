      *>--- conformance-case
      *> id: relation_literal_class_control
      *> rules: [SR-8.8.4.2.3-3, 2014-SR-8.8.4.1.1.2-3,
      *>    2002-SR-8.8.4.1.1.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.3 SR3 (§2002:8.8.4.1.1.2 SR3, §2014:8.8.4.1.1.2
      *> SR3): in format 1 of the relation condition "All literals
      *> shall be of class alphanumeric, national, or numeric."
      *> The control of the refusal of a boolean literal beside an
      *> alphanumeric item: an alphanumeric literal stands there, and
      *> the boolean literal stands beside a boolean item, in format 2.
      *> Fails if one of the two relations is refused or is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1RELLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "1".
       01  B1 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X1 = "1"
               DISPLAY "ALPHANUMERIC"
           END-IF
           IF B1 = B"1"
               DISPLAY "BOOLEAN"
           END-IF
           STOP RUN.
