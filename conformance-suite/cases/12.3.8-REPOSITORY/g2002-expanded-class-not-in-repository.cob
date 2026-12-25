      *>--- conformance-case
      *> id: g2002-expanded-class-not-in-repository
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-expanded-class-not-in-repository-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR4 - "shall be defined in the same REPOSITORY
      *> paragraph where object-class-name-1 is defined": RECCP, which
      *> is expanded, has no specifier in the paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. RECCAB.
       END CLASS RECCAB.
       IDENTIFICATION DIVISION.
       CLASS-ID. RECCPB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END CLASS RECCPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECCMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RECCAB
<<         CLASS REX EXPANDS RECCPB USING RECCAB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RECCMNB.
