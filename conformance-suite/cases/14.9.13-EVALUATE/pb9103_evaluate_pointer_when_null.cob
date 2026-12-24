      *>--- conformance-case
      *> id: pb9103_evaluate_pointer_when_null
      *> rules: [SR-14.9.13.3-7, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, 2002-SR-8.4.2.10.2-1,
      *>    2014-SR-8.4.2.10.2-1, SR-8.4.3.10.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9103. NULL may be used in a pointer relation
      *> condition (§2014:8.4.2.10.2 SR1), and an identifier that is
      *> a selection object "shall be valid operands for comparison
      *> to the corresponding operand in the set of selection
      *> subjects in accordance with 8.8.4.1.1, Relation conditions"
      *> (§2014:14.9.12.2 SR7a). So a pointer or an object reference
      *> is evaluated WHEN NULL, and NULL WHEN a pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9103C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X.
       01  PT USAGE POINTER.
       01  PP USAGE PROGRAM-POINTER.
       01  OB USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PT TO NULL
           SET PP TO NULL
           SET OB TO NULL
           PERFORM SHOW-PARA
           SET PT TO ADDRESS OF X
           PERFORM SHOW-PARA
           STOP RUN.
       SHOW-PARA.
           EVALUATE PT
               WHEN NULL DISPLAY "PT NULL"
               WHEN OTHER DISPLAY "PT SET"
           END-EVALUATE
           EVALUATE NULL
               WHEN PT DISPLAY "NULL PT"
               WHEN OTHER DISPLAY "NULL OTHER"
           END-EVALUATE
           EVALUATE PP ALSO OB
               WHEN NOT NULL ALSO ANY DISPLAY "PP SET"
               WHEN NULL ALSO NULL DISPLAY "PP OB NULL"
           END-EVALUATE.
