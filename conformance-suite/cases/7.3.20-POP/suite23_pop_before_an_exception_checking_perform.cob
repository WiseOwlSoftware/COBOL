      *>--- conformance-case
      *> id: suite23_pop_before_an_exception_checking_perform
      *> rules: [SR-7.3.20.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR4: "The POP directive shall not be specified
      *> within an exception checking PERFORM statement." Here it stands
      *> before the statement.
      *> The control of
      *> suite23-pop-inside-an-exception-checking-perform.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23POPF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
       >>PUSH LISTING
       >>POP LISTING
           PERFORM
               STRING "ABCD" DELIMITED BY SIZE INTO W-S
           WHEN EC-OVERFLOW-STRING
               DISPLAY "WHEN"
           END-PERFORM
           STOP RUN.
