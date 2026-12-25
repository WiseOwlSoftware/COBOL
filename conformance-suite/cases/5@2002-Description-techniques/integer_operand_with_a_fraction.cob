      *>--- conformance-case
      *> id: integer_operand_with_a_fraction
      *> rules: [2002-GR-5.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:5.4 GR3 b: "If standard arithmetic is in effect, the
      *> operand shall be equal to a standard intermediate data item
      *> that has the unique value zero or whose decimal fixed-point
      *> representation contains only zeros to the right of the decimal
      *> point." §2002:8.4.1.2.3 GR1 b: "If the evaluation of
      *> arithmetic-expression-1 does not result in an integer, the
      *> EC-BOUND-SUBSCRIPT exception condition is set to exist." 4.00 -
      *> 2 is the integer 2 and no condition is raised; 4.50 - 2 is not
      *> an integer, and the declarative reports the condition.
      *> Fails if the subscript 2.50 is truncated or rounded and an
      *> element is moved in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFRAC.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-AREA VALUE "ABC".
          03 T-EL PIC X OCCURS 3.
       01 W-X PIC 9V99.
       01 W-R PIC X.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-P.
           DISPLAY "NOT AN INTEGER".
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 4.00 TO W-X
           MOVE T-EL (W-X - 2) TO W-R
           DISPLAY W-R
           MOVE 4.50 TO W-X
           MOVE T-EL (W-X - 2) TO W-R
           DISPLAY "ACCEPTED"
           STOP RUN.
