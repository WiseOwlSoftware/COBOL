      *>--- conformance-case
      *> id: pb1390-abbreviated-relation-without-subject
      *> rules: [2002-GR-8.8.4.2.4.3-1, 2014-GR-8.8.4.2.4.3-1,
      *>    GR-8.8.4.12.4-1, 2014-SR-8.8.4.2.4-1, SR-8.8.4.12.1-1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The conditions of the IF statement show it"}
      *> control: pb1390-abbreviated-relation-without-subject-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.12.4 GR1 (§2002:8.8.4.2.4.3 GR1,
      *> §2014:8.8.4.2.4.3 GR1): "The insertion of an omitted subject
      *> and/or relational operator terminates once a complete simple
      *> condition is encountered within a complex condition." The
      *> class condition B IS NUMERIC is one, so < 2 after it has no
      *> subject to insert. Fails if A, the subject of the relation
      *> before it, or B, the item of the class condition, is
      *> inserted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSUBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF A = 3 OR B IS NUMERIC OR < 2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
