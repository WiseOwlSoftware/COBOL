      *>--- conformance-case
      *> id: pb8102_evaluate_single_literal_operands
      *> rules: [SR-14.9.13.3-6, SR-14.9.13.3-10, GR-14.9.13.4-1,
      *>     2002-SR-14.8.12.2-9, 2002-GR-14.8.12.3-1,
      *>     2014-SR-14.9.12.2-10, 2014-GR-14.9.12.3-1,
      *>    2002-GR-14.8.12.3-3, 2014-GR-14.9.12.3-3, GR-14.9.13.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> GR1 of EVALUATE (2002:14.8.12.3, 2014:14.9.12.3, 2023:14.9.13.4):
      *> "If an operand of the EVALUATE statement consists of a single
      *> literal, that operand is treated as a literal, not as an
      *> expression." The table of operand combinations leaves the cell
      *> of a literal subject and a literal object blank, and a blank is
      *> "an invalid combination" (2002 SR9, 2014 and 2023 SR10).
      *> Every pair below is a permitted cell of that table:
      *>   A  literal subject, boolean-expression object
      *>   B  boolean-expression subject (in parentheses, so not a single
      *>      literal), literal object
      *>   C  identifier subject, literal object
      *>   D  one-position boolean literals: SR6 c) and d) treat each as a
      *>      boolean expression for this WHEN phrase
      *>   E  literal subject, identifier object
      *>   F  constant-name (a literal) subject, arithmetic object
      *>   G  identifier subject, constant-name object
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8102C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KN CONSTANT AS 5.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       01 W PIC 1(4) VALUE B"1000".
       01 N PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE B"1000"
               WHEN A B-AND C DISPLAY "A Y"
               WHEN OTHER DISPLAY "A N"
           END-EVALUATE
           EVALUATE (B"1000")
               WHEN B"1000" DISPLAY "B Y"
               WHEN OTHER DISPLAY "B N"
           END-EVALUATE
           EVALUATE W
               WHEN B"1000" DISPLAY "C Y"
               WHEN OTHER DISPLAY "C N"
           END-EVALUATE
           EVALUATE B"1"
               WHEN B"1" DISPLAY "D Y"
               WHEN OTHER DISPLAY "D N"
           END-EVALUATE
           EVALUATE B"1000"
               WHEN C DISPLAY "E Y"
               WHEN OTHER DISPLAY "E N"
           END-EVALUATE
           EVALUATE KN
               WHEN N + 1 DISPLAY "F Y"
               WHEN OTHER DISPLAY "F N"
           END-EVALUATE
           EVALUATE N
               WHEN KN DISPLAY "G Y"
               WHEN OTHER DISPLAY "G N"
           END-EVALUATE
           STOP RUN.
