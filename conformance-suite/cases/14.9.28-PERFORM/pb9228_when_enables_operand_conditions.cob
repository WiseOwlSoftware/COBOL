*>--- conformance-case
*> id: pb9228_when_enables_operand_conditions
*> rules: [GR-14.9.28.4-14, GR-8.4.3.2.4-6, GR-14.6.13.1.3-4,
*>    GR-14.6.13.1.1-p6, GR-14.6.13.1.1-p9,
*>    GR-14.9.28.4-17, GR-14.6.13.1.1-p2]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> A WHEN phrase enables the checking of its exception-names, in a compilation group that has no
*> TURN directive (kb/Work PB9228).
*>
*> THE RULES:
*>  §2023:14.9.28.4 GR14 - "If checking for exception-name-1 or exception-name-2 is not enabled for
*>    imperative-statement-1 by a TURN directive, an implicit TURN directive for exception-name-1 or
*>    exception-name-2 is assumed before the first statement in imperative-statement-1."
*>  §2023:14.6.4 - "The identifiers within a statement are evaluated in left to right order as the
*>    first operation of the execution of that statement": operands, and then operators.
*>
*> LEG A: N is 5 and the table has at most 4 occurrences. The reference to an occurrence sets
*>   EC-BOUND-ODO: "A EC-BOUND-ODO".
*> LEG B: the subject 1 / Z divides by zero, T (I) is out of range. The identifiers are evaluated
*>   before the division, so the condition is the subscript's: "B BOUND".
*> LEG C: the argument of SQRT is negative. The operands are evaluated from left to right, so the
*>   condition of SQRT is raised and PB9228QF, written after it, is not activated: "C ARGUMENT" and
*>   no "QF RAN".
*> LEG D: an inner PERFORM on the line of the outer one enables EC-SIZE beside the outer EC-BOUND. Both
*>   are enabled in the inner statement, which raises none; after the inner END-PERFORM the
*>   checking of the outer one is in force again: "D INNER", "D BOUND".
*> LEG E: EC-ALL and a level-2 name enable every name under them: "E EC-BOUND-SUBSCRIPT", "E
*>   EC-BOUND-REF-MOD".
*>
*> Each condition is fatal, so each WHEN phrase leaves by EXIT PERFORM: at its end GR20 would end the run
*> unit (§2023:14.6.13.1.3).
*>
*> WHY EACH LEG CAN FAIL: a compiler that takes only TURN directives for an enabling displays "NOT
*> RAISED" (A, E), evaluates B by its operators and displays "B SIZE", or runs the function in C.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB9228QF.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING A RETURNING R.
P1.
    DISPLAY "QF RAN"
    MOVE A TO R
    GOBACK.
END FUNCTION PB9228QF.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9228A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB9228QF
    FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 5.
01 OD.
   05 OT PIC 9 OCCURS 1 TO 4 DEPENDING ON N.
01 TB VALUE "1234".
   05 T PIC 9 OCCURS 4.
01 K PIC 9 VALUE 3.
01 I PIC 99 VALUE 5.
01 J PIC 9(4) VALUE 2.
01 Z PIC 9 VALUE 0.
01 X PIC X(4) VALUE "ABCD".
01 R PIC S9(8)V99.
01 S PIC X(31).
PROCEDURE DIVISION.
MAIN-P.
    PERFORM
      MOVE OT (K) TO R
      DISPLAY "A NOT RAISED"
      WHEN EC-BOUND-ODO
        MOVE EXCEPTION-STATUS TO S DISPLAY "A " S EXIT PERFORM
    END-PERFORM
    PERFORM
      EVALUATE 1 / Z ALSO T (I)
        WHEN 1 ALSO 1 DISPLAY "B WHEN"
      END-EVALUATE
      WHEN EC-BOUND DISPLAY "B BOUND" EXIT PERFORM
      WHEN EC-SIZE DISPLAY "B SIZE" EXIT PERFORM
    END-PERFORM
    PERFORM
      COMPUTE R = SQRT (0 - 1) + PB9228QF (J)
      DISPLAY "C NOT RAISED"
      WHEN EC-ARGUMENT DISPLAY "C ARGUMENT" EXIT PERFORM
    END-PERFORM
    PERFORM PERFORM DISPLAY "D INNER" WHEN EC-SIZE DISPLAY "D SIZE" END-PERFORM MOVE T (I) TO R
      DISPLAY "D NOT RAISED"
      WHEN EC-BOUND DISPLAY "D BOUND" EXIT PERFORM
    END-PERFORM
    PERFORM
      MOVE T (I) TO R
      DISPLAY "E NOT RAISED"
      WHEN EC-ALL MOVE EXCEPTION-STATUS TO S DISPLAY "E " S EXIT PERFORM
    END-PERFORM
    PERFORM
      DISPLAY X (I:1)
      DISPLAY "E NOT RAISED"
      WHEN EC-BOUND MOVE EXCEPTION-STATUS TO S DISPLAY "E " S EXIT PERFORM
    END-PERFORM
    STOP RUN.
END PROGRAM PB9228A.
