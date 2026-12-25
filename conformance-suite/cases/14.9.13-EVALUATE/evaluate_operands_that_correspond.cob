      *>--- conformance-case
      *> id: evaluate_operands_that_correspond
      *> rules: [2002-SR-14.8.12.2-9, 2014-SR-14.9.12.2-10,
      *>    SR-14.9.13.3-10, SR-14.9.13.3-7, 2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR10 Table 15 (§2014:14.9.12.2 SR10,
      *> §2002:14.8.12.2 SR9, both Table 16): one permitted pair for
      *> each kind of selection subject except an identifier. A
      *> condition, TRUE and FALSE with a condition, a literal with an
      *> identifier, an arithmetic expression with one, and a boolean
      *> expression with one. Each pair matches.
      *> The control of the flagged tests
      *> evaluate-...-object-against-..., each of which writes a pair
      *> that the table leaves blank in place of one of these. Fails if
      *> a permitted pair is refused or does not match.
       PROGRAM-ID. K6T15OK.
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
