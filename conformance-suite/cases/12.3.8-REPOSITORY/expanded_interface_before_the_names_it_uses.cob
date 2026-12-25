      *>--- conformance-case
      *> id: expanded_interface_before_the_names_it_uses
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7,
      *>    2002-SR-12.2.7.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR7 asks that the interface that is expanded and
      *> the actual parameters "shall be defined in the same REPOSITORY
      *> paragraph", and gives no order; §2014:12.3.7.2 SR7 and
      *> §2002:12.2.7.2 SR7 say the same.
      *> The specifier of J stands first; PIFO, which it expands, and
      *> ITEMCO, its actual parameter, are defined after it. Fails if a
      *> specifier may use the names already read only.
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEMCO.
       END CLASS ITEMCO.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PIFO USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE PIFO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIFOMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE J EXPANDS PIFO USING ITEMCO
           INTERFACE PIFO
           CLASS ITEMCO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PIFOMAIN.
