      *>--- conformance-case
      *> id: suite23-turn-in-a-when-phrase-of-an-exception-checking-perform
      *> rules: [SR-7.3.25.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_turn_around_an_exception_checking_perform
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR5: "A TURN directive shall not be specified
      *> within an exception processing PERFORM statement."
      *> The marked directive stands in the WHEN phrase of the
      *> statement. The control has the same directive before a PERFORM
      *> statement of this form and after it.
      *> Fails if the statement is taken to end before its first WHEN
      *> phrase, so that the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23TURNW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
<<     >>TURN EC-OVERFLOW-STRING CHECKING ON
               DISPLAY "WHEN"
           END-PERFORM
           STOP RUN.
