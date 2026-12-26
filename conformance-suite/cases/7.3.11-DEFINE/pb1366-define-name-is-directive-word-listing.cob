      *>--- conformance-case
      *> id: pb1366-define-name-is-directive-word-listing
      *> rules: [SR-7.3.11.3-1, 2014-SR-7.3.9.2-1, 2014-SR-7.3.7.3.2-1,
      *>    2014-SR-8.12-p1, SR-8.12-p1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: define_directive_with_a_user_word
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR1: "Compilation-variable-name-1 shall not be
      *> the same as a compiler-directive word." LISTING is one of
      *> §2023:8.12, of another directive.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSER.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE LISTING AS 1
       >>IF V IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
