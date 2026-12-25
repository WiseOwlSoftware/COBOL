      *>--- conformance-case
      *> id: define-of-a-directive-word-of-2023
      *> rules: [SR-8.12-p1, SR-7.3.11.3-1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "PUSH is a
      *>    compiler-directive word of 2023"}
      *> control: define_directive_with_a_user_word
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR1: "Compilation-variable-name-1 shall not be
      *> the same as a compiler-directive word." PUSH is a word of the
      *> list of §2023:8.12 and of no earlier list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSER.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE PUSH AS 1
       >>IF V IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
