      *>--- conformance-case
      *> id: g2def02_exponentiation_refused
      *> rules: [2002-SR-7.2.9.2-3, 2014-SR-7.3.9.2-3,
      *>    SR-7.3.11.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.9.2 SR3 with §2002:7.2.5.1 SR1a - "The
      *>   exponentiation operator shall not be specified".
      *>   The DEFINE operand violates the rule; the program is
      *>   refused at 2002 and 2014 (accepted forms: g2def01).
       >>DEFINE X1 AS 2 ** 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DEF02.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "END"
           STOP RUN.
