      *>--- conformance-case
      *> id: call-zero-length-literal-as-prototype
      *> rules: [2014-SR-14.9.4.2-2, SR-14.9.4.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: call-literal-as-prototype-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR2 (§2014:14.9.4.2 SR2), under the heading of
      *> every format: literal-1 "shall not be a zero-length literal".
      *> The literal on the marked line holds no character and stands
      *> before AS and a program-prototype-name. The control writes the
      *> name of the program there. Fails if a compiler checks
      *> literal-1 only in a CALL without AS. COBOL 2002 does not state
      *> the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LZAS IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM P3LZAS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LZA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P3LZAS.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "" AS P3LZAS
           DISPLAY "RETURNED"
           STOP RUN.
       END PROGRAM P3LZA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LZAS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM P3LZAS.
