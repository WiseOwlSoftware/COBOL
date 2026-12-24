      *>--- conformance-case
      *> id: pb1366-define-name-is-directive-word-off
      *> rules: [SR-7.3.11.3-1, SR-7.3.3-7, 2014-SR-7.3.9.2-1,
      *>    2014-SR-7.3.7.3.2-1, 2014-SR-7.3.2-7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: define_directive_with_a_user_word
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR1: "Compilation-variable-name-1 shall not be
      *> the same as a compiler-directive word." §2023:7.3.3 SR7: a
      *> compiler-directive word of the general format of a directive
      *> "is reserved within the context of that directive". OFF is a
      *> word of the DEFINE directive itself.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSER.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE OFF AS 1
       >>IF V IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
