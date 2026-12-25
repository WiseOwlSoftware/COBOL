      *>--- conformance-case
      *> id: define-directive-again-in-the-second-program
      *> rules: [SR-7.3.11.3-2, 2014-SR-7.3.9.2-2, 2002-SR-7.2.9.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: define_directives_with_override_after_each_value
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR2 (§2014:7.3.9.2 SR2, §2002:7.2.9.2 SR2):
      *> without OFF and OVERRIDE the name "shall not have been
      *> declared previously within the same compilation group", or
      *> "the last previous DEFINE directive" of it had OFF or "the
      *> same value". The name is declared before the first program and
      *> again, with another value, in the second program of the group.
      *> Fails if the marked line is accepted in silence.
       >>DEFINE G AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BDFA.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>DEFINE V AS 2 OVERRIDE
       >>DEFINE V AS 1 OVERRIDE
       >>DEFINE W AS 1
       >>DEFINE W AS OFF
       >>DEFINE W AS 2
       >>DEFINE W AS 3 OVERRIDE
       >>IF V = 1 AND W = 3
           DISPLAY "V 1 W 3"
       >>ELSE
           DISPLAY "WRONG"
       >>END-IF
           CALL "P3BDFB"
           STOP RUN.
       END PROGRAM P3BDFA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BDFB.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DEFINE G AS 2
       >>IF G = 2
           DISPLAY "G 2"
       >>ELSE
           DISPLAY "WRONG"
       >>END-IF
           GOBACK.
       END PROGRAM P3BDFB.
