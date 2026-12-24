      *>--- conformance-case
      *> id: suite23_push_before_an_exception_checking_perform
      *> rules: [SR-7.3.22.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR4: "The PUSH directive shall not be specified
      *> within an exception checking PERFORM statement." Here it stands
      *> before the statement.
      *> The control of
      *> suite23-push-inside-an-exception-checking-perform.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PUSHF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH LISTING
           PERFORM
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
               DISPLAY "WHEN"
           END-PERFORM
           STOP RUN.
