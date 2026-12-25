      *>--- conformance-case
      *> id: suite23_turn_around_an_exception_checking_perform
      *> rules: [SR-7.3.25.3-5]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR5: "A TURN directive shall not be specified
      *> within an exception processing PERFORM statement." The legal
      *> places are outside the statement: one directive stands before
      *> the PERFORM and one after its END-PERFORM, and both act. A
      *> STRING statement that overflows runs before the first (not
      *> checked, §2023:7.3.25.4 GR1), after it (checked: the
      *> declarative runs), in the PERFORM (its WHEN phrase runs),
      *> after it (checked still) and after the directive with OFF (not
      *> checked). An in-line PERFORM without a WHEN phrase is no such
      *> statement: the directive in it is legal and acts (checked).
      *> Fails if a directive next to the statement is refused or has
      *> no effect, or if the end of the PERFORM turns off the checking
      *> that the TURN directive before it turned on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23TURNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-P.
           DISPLAY "CHECKED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "1"
       >>TURN EC-OVERFLOW-STRING CHECKING ON
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "2"
           PERFORM
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
               DISPLAY "WHEN"
           END-PERFORM
           DISPLAY "3"
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "4"
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "5"
           PERFORM 1 TIMES
       >>TURN EC-OVERFLOW-STRING CHECKING ON
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           END-PERFORM
           DISPLAY "6"
           STOP RUN.
