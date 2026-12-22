      *>--- conformance-case
      *> id: 2002-SR-11_2_2-4-2
      *> rules: [2002-SR-11.2.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR4: "Class-name-2 shall not be the name of a
      *> parameterized class that expands class-name-1 directly or
      *> indirectly." GENC inherits from MIDC, which inherits from
      *> XC1, an expansion of GENC.
       IDENTIFICATION DIVISION.
       CLASS-ID. ACTP.
       END CLASS ACTP.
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
       CLASS-ID. GENC INHERITS FROM MIDC USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MIDC
           CLASS T.
       END CLASS GENC.
