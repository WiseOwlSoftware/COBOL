      *>--- conformance-case
      *> id: 2002-SR-11_2_2-4-3
      *> rules: [2002-SR-11.2.2-4, 2014-GR-9.3.12-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR4, the legal side: a parameterized class
      *> inherits from a class that expands no form of it, and a
      *> program uses its expansion.
       IDENTIFICATION DIVISION.
       CLASS-ID. ACTP.
       END CLASS ACTP.
       IDENTIFICATION DIVISION.
       CLASS-ID. GENC INHERITS FROM ACTP USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACTP
           CLASS T.
       END CLASS GENC.
       IDENTIFICATION DIVISION.
       CLASS-ID. MIDC INHERITS FROM XC1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACTP
           CLASS GENC
           CLASS XC1 EXPANDS GENC USING ACTP.
       END CLASS MIDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPCTL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM EXPCTL.
