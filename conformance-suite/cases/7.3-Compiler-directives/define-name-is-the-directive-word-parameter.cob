      *>--- conformance-case
      *> id: define-name-is-the-directive-word-parameter
      *> rules: [2002-SR-7.2.2-7, 2014-SR-7.3.2-7, SR-7.3.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: define-name-is-the-directive-word-parameter-control
      *> source-format: fixed
      *>---
      *> §2002:7.2.2 SR7: "A compiler-directive word is reserved within
      *> the context of the compiler directive in which it is
      *> specified." PARAMETER is a word of the general format of the
      *> DEFINE directive (§2002:7.2.9.1) and no reserved word of the
      *> language (§2002:8.9), so this rule alone refuses it as the name
      *> of a compilation variable.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFPARM.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE PARAMETER AS 1
           DISPLAY "OK"
           STOP RUN.
