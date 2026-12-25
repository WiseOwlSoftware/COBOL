      *>--- conformance-case
      *> id: operand-alone-after-a-class-condition-85
      *> rules: [1985-GR-VI.6.3.3-p3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: operand-alone-after-a-class-condition-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.3: "This insertion of an omitted subject and/or
      *> relational operator terminates once a complete simple condition
      *> is encountered within a complex condition." The class condition
      *> X NUMERIC is a complete simple condition, so nothing is
      *> inserted before the literal 1 that follows it, and the literal
      *> alone is no condition. Fails if the subject and operator of A =
      *> 2 are carried across the class condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPALCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  X PIC X VALUE "5".
       PROCEDURE DIVISION.
       P1.
<<         IF A = 2 OR X NUMERIC OR 1 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
