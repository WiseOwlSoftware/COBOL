      *>--- conformance-case
      *> id: pb9103_noninteger_literal_subscript
      *> rules: [2002-GR-8.4.1.2.3-1, 2014-GR-8.4.1.2.3-1,
      *>    GR-8.4.2.3.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9103. A subscript is arithmetic-expression-1
      *> (§2014:8.4.1.2.1), and the literal 1.5 is one, so E (1.5) is
      *> legal source. No syntax rule asks for an integer: "If the
      *> evaluation of arithmetic-expression-1 does not result in an
      *> integer, the EC-BOUND-SUBSCRIPT exception condition is set
      *> to exist" (§2014:8.4.1.2.3 GR1b), a condition of the run.
      *> UNCHECKED: determination D-FATAL-UNCHECKED drops the
      *> fraction, so E (1.5) is E (1) and E (3.9) is E (3). CHECKED:
      *> the declarative runs, and its RESUME goes on after the
      *> DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9103A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "12345".
           05 E PIC 9 OCCURS 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-PARA.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           DISPLAY "UNCHECKED " E (1.5) " " E (3.9)
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
           DISPLAY "CHECKED " E (2.0)
           DISPLAY "CHECKED " E (1.5)
           DISPLAY "END"
           STOP RUN.
