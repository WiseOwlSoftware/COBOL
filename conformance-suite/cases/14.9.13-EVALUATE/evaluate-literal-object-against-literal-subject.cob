      *>--- conformance-case
      *> id: evaluate-literal-object-against-literal-subject
      *> rules: [2002-SR-14.8.12.2-9, 2014-SR-14.9.12.2-10,
      *>    SR-14.9.13.3-10, 2002-GR-14.8.12.3-1,
      *>    2014-GR-14.9.12.3-1, GR-14.9.13.4-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a single literal
      *>    is an operand of the kind literal, and the table of the
      *>    syntax rule admits no pair of two literals"}
      *> control: evaluate_operands_that_correspond
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR10 (§2014:14.9.12.2 SR10, §2002:14.8.12.2
      *> SR9): "The permissible combinations of selection subject and
      *> selection object operands are indicated in" a table, in which
      *> "A space indicates an invalid combination". The table leaves
      *> this one blank: the subject is the literal 5 and the object is
      *> a literal too.
      *> §2023:14.9.13.4 GR1 (§2014:14.9.12.3 GR1, §2002:14.8.12.3
      *> GR1): an operand that "consists of a single literal" is
      *> "treated as a literal, not as an expression". As arithmetic
      *> expressions the two operands would be a permitted pair, as
      *> N + 0 and M + 0 below are.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. K6T1506.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 5.
       01 M PIC 99 VALUE 5.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE N = 5 WHEN M = 5
                DISPLAY "CONDITION"
           END-EVALUATE
           EVALUATE TRUE WHEN M = 5
                DISPLAY "TRUE"
           END-EVALUATE
           EVALUATE FALSE WHEN M = 6
                DISPLAY "FALSE"
           END-EVALUATE
<<         EVALUATE 5 WHEN 5
                DISPLAY "LITERAL"
           END-EVALUATE
           EVALUATE N + 0 WHEN M + 0
                DISPLAY "ARITHMETIC"
           END-EVALUATE
           EVALUATE A B-AND C WHEN C B-AND A
                DISPLAY "BOOLEAN"
           END-EVALUATE
           STOP RUN.
