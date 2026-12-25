      *>--- conformance-case
      *> id: pb1366-define-name-is-directive-word-imp
      *> rules: [SR-7.3.3-9, SR-7.3.11.3-1, SR-8.12-p1,
      *>    2014-SR-7.3.2-9, 2014-SR-8.12-p1, 2014-SR-7.3.2-7,
      *>    2014-SR-7.3.9.2-1, 2014-SR-7.3.7.3.2-1, 2002-SR-7.2.2-9,
      *>    SR-7.3.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: define_directive_with_a_user_word
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR9: "The compiler-directive word 'IMP' is reserved
      *> for use by the implementor." §2023:7.3.11.3 SR1:
      *> "Compilation-variable-name-1 shall not be the same as a
      *> compiler-directive word."
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSER.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE IMP AS 1
       >>IF V IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
