      *>--- conformance-case
      *> id: suite23-pop-inside-an-exception-checking-perform
      *> rules: [SR-7.3.20.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_pop_before_an_exception_checking_perform
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR4: "The POP directive shall not be specified
      *> within an exception checking PERFORM statement." The marked one
      *> stands in it.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23POPF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH LISTING
           PERFORM
<<     >>POP LISTING
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
               DISPLAY "WHEN"
           END-PERFORM
           STOP RUN.
