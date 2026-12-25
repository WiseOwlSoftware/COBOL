      *>--- conformance-case
      *> id: pb1366-define-name-is-directive-word-exception-name
      *> rules: [SR-7.3.11.3-1, SR-8.12-p1, SR-8.12-p2,
      *>    2014-SR-7.3.9.2-1, 2014-SR-8.12-p2, 2002-SR-8.12-p2,
      *>    2002-SR-7.2.9.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: compilation_variable_like_an_exception_name_control
      *> source-format: fixed
      *>---
      *> §2023:8.12: "all of the exception-names specified in
      *> 14.6.13.1, Exception conditions, are reserved in the context
      *> of compiler directives." §2023:7.3.11.3 SR1:
      *> "Compilation-variable-name-1 shall not be the same as a
      *> compiler-directive word." EC-SIZE is an exception-name, and
      *> the marked directive defines it.
<<     >>DEFINE EC-SIZE AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1366N04.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 1
           DISPLAY "ONE"
       >>ELSE
           DISPLAY "ANOTHER"
       >>END-IF
           STOP RUN.
