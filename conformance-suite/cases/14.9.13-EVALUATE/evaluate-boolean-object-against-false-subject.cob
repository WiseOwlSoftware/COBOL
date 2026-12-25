      *>--- conformance-case
      *> id: evaluate-boolean-object-against-false-subject
      *> rules: [2002-SR-14.8.12.2-9, 2014-SR-14.9.12.2-10,
      *>    SR-14.9.13.3-10, SR-14.9.13.3-6, 2002-SR-14.8.12.2-6,
      *>    2014-SR-14.9.12.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_operands_that_correspond
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR10 (§2014:14.9.12.2 SR10, §2002:14.8.12.2
      *> SR9): "The permissible combinations of selection subject and
      *> selection object operands are indicated in" a table, in which
      *> "A space indicates an invalid combination". The table leaves
      *> this one blank: the subject is FALSE and the object is a
      *> boolean expression of four positions, which is no condition
      *> (SR6). Fails if the marked line is accepted in silence.
       PROGRAM-ID. K6T1505.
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
<<         EVALUATE FALSE WHEN A B-AND C
                DISPLAY "FALSE"
           END-EVALUATE
           EVALUATE 5 WHEN M
                DISPLAY "LITERAL"
           END-EVALUATE
           EVALUATE N + 0 WHEN M + 0
                DISPLAY "ARITHMETIC"
           END-EVALUATE
           EVALUATE A B-AND C WHEN C B-AND A
                DISPLAY "BOOLEAN"
           END-EVALUATE
           STOP RUN.
