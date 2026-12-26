      *>--- conformance-case
      *> id: relation-of-two-literals-second-in-a-condition
      *> rules: [SR-8.8.4.2.1-p7, 2014-SR-8.8.4.1.1-p6,
      *>    2002-SR-8.8.4.1.1-p5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    relation-of-two-literals-second-in-a-condition-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1 (§2014:8.8.4.1.1, §2002:8.8.4.1.1): "A
      *> relation condition shall contain at least one reference to an
      *> operand that is not a literal." The first relation condition
      *> of the marked line has one, the second one compares two
      *> alphanumeric literals. Fails if only the first relation
      *> condition of a condition is checked, or only relations of
      *> numeric literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10RL2F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF A = 1 OR "A" = "B" DISPLAY "NO" END-IF
           DISPLAY "END"
           STOP RUN.
