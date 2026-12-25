      *>--- conformance-case
      *> id: define-name-is-exception-name-ec-bound-subscript
      *> rules: [SR-8.12-p2, SR-7.3.11.3-1, 2014-SR-8.12-p2,
      *>    2014-SR-7.3.9.2-1, 2002-SR-8.12-p2, 2002-SR-7.2.9.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: compilation_variable_like_an_exception_name_control
      *> source-format: fixed
      *>---
      *> §2023:8.12: "all of the exception-names specified in
      *> 14.6.13.1, Exception conditions, are reserved in the context
      *> of compiler directives." §2023:7.3.11.3 SR1:
      *> "Compilation-variable-name-1 shall not be the same as a
      *> compiler-directive word." EC-BOUND-SUBSCRIPT is
      *> an exception-name of level 3.
      *> Fails if the marked directive is accepted in silence: if only
      *> the names of level 2, as EC-SIZE, are reserved.
<<     >>DEFINE EC-BOUND-SUBSCRIPT AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P31ECB.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 1
           DISPLAY "ONE"
       >>ELSE
           DISPLAY "ANOTHER"
       >>END-IF
           STOP RUN.
