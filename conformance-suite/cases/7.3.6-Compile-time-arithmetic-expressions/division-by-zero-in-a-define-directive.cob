      *>--- conformance-case
      *> id: division-by-zero-in-a-define-directive
      *> rules: [SR-7.3.6.2-1, 2014-SR-7.3.5.1-1, 2002-SR-7.2.5.1-1,
      *>    SR-7.3.11.3-3, 2014-SR-7.3.9.2-3, 2002-SR-7.2.9.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: compile_time_product_and_quotient
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.2 SR1 c): "The expression shall be specified in
      *> such a way that a division by zero cannot occur." §2014:7.3.5.1
      *> SR1 c) and §2002:7.2.5.1 SR1 c) say the same with "does not
      *> occur".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTPQ.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 2 * 3
<<     >>DEFINE W AS 6 / 0
       >>IF V = 6
           DISPLAY "SIX"
       >>END-IF
       >>IF W = 3
           DISPLAY "THREE"
       >>END-IF
           STOP RUN.
