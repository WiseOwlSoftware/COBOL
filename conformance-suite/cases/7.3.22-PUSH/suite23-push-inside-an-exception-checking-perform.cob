      *>--- conformance-case
      *> id: suite23-push-inside-an-exception-checking-perform
      *> rules: [SR-7.3.22.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_before_an_exception_checking_perform
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR4: "The PUSH directive shall not be specified
      *> within an exception checking PERFORM statement." The marked one
      *> stands in it.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PUSHF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
<<     >>PUSH LISTING
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
               DISPLAY "WHEN"
           END-PERFORM
           STOP RUN.
