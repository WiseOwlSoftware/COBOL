      *>--- conformance-case
      *> id: g2002-expanded-class-interface-not-in-repository
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-expanded-class-interface-not-in-repository-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR4 - "shall be defined in the same REPOSITORY
      *> paragraph where object-class-name-1 is defined": RECIA, the
      *> actual parameter, has no specifier in the paragraph.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RECIAB.
       END INTERFACE RECIAB.
       IDENTIFICATION DIVISION.
       CLASS-ID. RECIPB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE T.
       END CLASS RECIPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECIMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RECIPB
<<         CLASS REX EXPANDS RECIPB USING RECIAB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RECIMNB.
