      *>--- conformance-case
      *> id: 2014-SR-7_3_9_2-2-legal
      *> rules: [2014-SR-7.3.9.2-2, 2002-SR-7.2.9.2-2, SR-7.3.11.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:7.3.9.2 SR2 (§2002:7.2.9.2, §2023:7.3.11.3): a DEFINE
      *> directive may follow another for the same variable if the last
      *> previous one "shall have specified the same value". The third
      *> directive writes the value 3 as the expression 1 + 2. After
      *> the OFF phrase V takes another value.
      *> Fails if the texts of the operands are compared and not their
      *> values, so that the third directive is refused.
       >>DEFINE V AS 3
       >>DEFINE V AS 3
       >>DEFINE V AS 1 + 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2OK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF V = 3
           DISPLAY "SAME VALUE"
       >>END-IF
       >>DEFINE V OFF
       >>DEFINE V AS 2
       >>IF V = 2
           DISPLAY "OK"
       >>END-IF
           STOP RUN.
