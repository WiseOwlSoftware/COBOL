      *>--- conformance-case
      *> id: compilation_variable_like_an_exception_name_control
      *> rules: [SR-7.3.11.3-1, SR-8.12-p2, 2014-SR-7.3.9.2-1,
      *>    2014-SR-8.12-p2, 2002-SR-8.12-p2, 2002-SR-7.2.9.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.12: "all of the exception-names specified in
      *> 14.6.13.1, Exception conditions, are reserved in the context
      *> of compiler directives." §2023:7.3.11.3 SR1:
      *> "Compilation-variable-name-1 shall not be the same as a
      *> compiler-directive word." §2014:8.12 and §2014:7.3.9.2 SR1 say
      *> the same.
      *> The control of the refusal of EC-SIZE as a compilation
      *> variable: EC-SIZED is no exception-name, so it may be one.
      *> Fails if a word that only begins like an exception-name is
      *> refused, or has another value.
       >>DEFINE EC-SIZED AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ECDIR.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF EC-SIZED = 1
           DISPLAY "ONE"
       >>ELSE
           DISPLAY "ANOTHER"
       >>END-IF
           STOP RUN.
