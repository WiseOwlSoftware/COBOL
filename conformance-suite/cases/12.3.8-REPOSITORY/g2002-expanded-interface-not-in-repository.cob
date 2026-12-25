      *>--- conformance-case
      *> id: g2002-expanded-interface-not-in-repository
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-expanded-interface-not-in-repository-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR7 - "shall be defined in the same REPOSITORY
      *> paragraph where interface-name-2 is defined": REICP, which is
      *> expanded, has no specifier in the paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. REICAB.
       END CLASS REICAB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REICPB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE REICPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REICMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS REICAB
<<         INTERFACE REX EXPANDS REICPB USING REICAB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM REICMNB.
