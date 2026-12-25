      *>--- conformance-case
      *> id: g2002-expanded-interface-interface-not-in-repository
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-expanded-interface-interface-not-in-repository-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR7 - "shall be defined in the same REPOSITORY
      *> paragraph where interface-name-2 is defined": REIIA, the actual
      *> parameter, has no specifier in the paragraph.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REIIAB.
       END INTERFACE REIIAB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REIIPB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE T.
       END INTERFACE REIIPB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REIIMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE REIIPB
<<         INTERFACE REX EXPANDS REIIPB USING REIIAB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM REIIMNB.
