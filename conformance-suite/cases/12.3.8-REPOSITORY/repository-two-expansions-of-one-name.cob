      *>--- conformance-case
      *> id: repository-two-expansions-of-one-name
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: repository-two-expansions-of-one-name-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR1 - "all the specifications for that name
      *> shall be identical": the two specifiers of RTEH expand the
      *> same class, each with another actual parameter. Fails if a
      *> compiler compares the kind of the specifiers and not their
      *> EXPANDS phrases.
       IDENTIFICATION DIVISION.
       CLASS-ID. RTEBOX.
       END CLASS RTEBOX.
       IDENTIFICATION DIVISION.
       CLASS-ID. RTEBAG.
       END CLASS RTEBAG.
       IDENTIFICATION DIVISION.
       CLASS-ID. RTEHLD USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS RTEHLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTEMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RTEBOX
           CLASS RTEBAG
           CLASS RTEHLD
           CLASS RTEH EXPANDS RTEHLD USING RTEBOX
<<         CLASS RTEH EXPANDS RTEHLD USING RTEBAG.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM RTEMN.
