      *>--- conformance-case
      *> id: g2002-repository-two-interface-specifiers
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-two-interface-specifiers-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR1 - "all the specifications for that name
      *> shall be identical": the first specifier of RPIONE has no
      *> literal and the second has one.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RPIONE.
       END INTERFACE RPIONE.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RPITWO AS "RPITWO".
       END INTERFACE RPITWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPIMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE RPIONE
<<         INTERFACE RPIONE AS "RPITWO".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPIMN.
