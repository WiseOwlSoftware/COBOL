      *>--- conformance-case
      *> id: pb1366-defined-condition-directive-word
      *> rules: [SR-7.3.8.4.3-1, 2014-SR-7.3.7.3.2-1,
      *>    2014-SR-7.3.9.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: define_directive_with_a_user_word
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.4.3 SR1, of the defined condition:
      *> "Compilation-variable-name-1 shall not be the same as a
      *> compiler-directive word."
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSER.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
<<     >>IF LISTING IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
