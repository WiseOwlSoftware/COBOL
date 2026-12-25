      *>--- conformance-case
      *> id: expands-second-parameter-not-in-repository
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: expands-second-parameter-not-in-repository-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR4 - the names after USING "shall be defined in
      *> the same REPOSITORY paragraph where object-class-name-1 is
      *> defined". The first of the two actual parameters, XSPCA, has a
      *> specifier in the paragraph; the second, XSPCB, is a class of the
      *> compilation group and has none.
      *> Fails if only the first actual parameter is looked up in the
      *> paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPCA.
       END CLASS XSPCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPCB.
       END CLASS XSPCB.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPCP USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END CLASS XSPCP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XSPCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XSPCP
           CLASS XSPCA
<<         CLASS XPD EXPANDS XSPCP USING XSPCA XSPCB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM XSPCM.
