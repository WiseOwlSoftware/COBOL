      *>--- conformance-case
      *> id: define-of-a-directive-word-of-2014
      *> rules: [2014-SR-8.12-p1, 2014-SR-7.3.9.2-1, SR-8.12-p1,
      *>    SR-7.3.11.3-1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "FLAG-02 is a
      *>    compiler-directive word from 2014 on"}
      *> control: define_directive_with_a_user_word
      *> source-format: fixed
      *>---
      *> §2014:7.3.9.2 SR1 (§2023:7.3.11.3 SR1):
      *> "Compilation-variable-name-1 shall not be the same as a
      *> compiler-directive word." FLAG-02 is a word of the lists of
      *> §2014:8.12 and §2023:8.12; the list of §2002:8.12 does not
      *> have it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFUSER.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE FLAG-02 AS 1
       >>IF V IS DEFINED
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           STOP RUN.
