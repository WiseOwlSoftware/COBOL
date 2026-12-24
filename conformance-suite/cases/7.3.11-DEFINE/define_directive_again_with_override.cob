      *>--- conformance-case
      *> id: define_directive_again_with_override
      *> rules: [SR-7.3.11.3-2, 2014-SR-7.3.9.2-2, 2002-SR-7.2.9.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR2 (§2014:7.3.9.2 SR2, §2002:7.2.9.2 SR2): a
      *> name is declared again with another value only with OVERRIDE,
      *> or after OFF.
      *> The control of define-directive-again-with-another-value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFTWICE.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>DEFINE V AS 2 OVERRIDE
       >>IF V = 2
           DISPLAY "TWO"
       >>ELSE
           DISPLAY "NOT TWO"
       >>END-IF
           STOP RUN.
