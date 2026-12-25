      *>--- conformance-case
      *> id: suite23-push-in-a-when-phrase-of-an-exception-checking-perform
      *> rules: [SR-7.3.22.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_before_an_exception_checking_perform
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR4: "The PUSH directive shall not be specified
      *> within an exception checking PERFORM statement." The marked one
      *> stands in the WHEN phrase, before the statement of the phrase.
      *> Fails if the statement is taken to end before its first WHEN
      *> phrase, so that the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PUSHW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
<<     >>PUSH LISTING
               DISPLAY "WHEN"
           END-PERFORM
           STOP RUN.
