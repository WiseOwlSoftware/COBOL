      *>--- conformance-case
      *> id: define-of-an-exception-name-of-2023
      *> rules: [SR-8.12-p2, SR-7.3.11.3-1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "EC-MCS is an
      *>    exception-name of 2023"}
      *> control: compilation_variable_like_an_exception_name_control
      *> source-format: fixed
      *>---
      *> §2023:8.12: "all of the exception-names specified in
      *> 14.6.13.1, Exception conditions, are reserved in the context
      *> of compiler directives." EC-MCS is one of the exception-names
      *> that §2023:14.6.13.1.1 adds to those of 2014, so the marked
      *> directive may not define it.
<<     >>DEFINE EC-MCS AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8DEFX.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 1
           DISPLAY "ONE"
       >>ELSE
           DISPLAY "ANOTHER"
       >>END-IF
           STOP RUN.
