      *>--- conformance-case
      *> id: suite23-pop-in-a-when-phrase-of-a-perform
      *> rules: [SR-7.3.20.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_pop_before_an_exception_checking_perform
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR4: "The POP directive shall not be specified
      *> within an exception checking PERFORM statement." The marked
      *> one stands in the statements of its WHEN phrase.
      *> Fails if the marked line is accepted in silence: a compiler
      *> for which the statement ends at its first WHEN phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23POPF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH LISTING
           PERFORM
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
<<     >>POP LISTING
               DISPLAY "WHEN"
           END-PERFORM
           STOP RUN.
