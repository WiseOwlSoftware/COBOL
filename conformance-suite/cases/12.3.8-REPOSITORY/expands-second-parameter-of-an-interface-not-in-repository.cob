      *>--- conformance-case
      *> id: expands-second-parameter-of-an-interface-not-in-repository
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: expands-second-parameter-of-an-interface-not-in-repository-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR7 - the names after USING "shall be defined in
      *> the same REPOSITORY paragraph where interface-name-2 is
      *> defined". The first of the two actual parameters, XSPIA, has a
      *> specifier in the paragraph; the second, XSPIB, is a class of the
      *> compilation group and has none.
      *> Fails if only the first actual parameter is looked up in the
      *> paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPIA.
       END CLASS XSPIA.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPIB.
       END CLASS XSPIB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. XSPIP USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END INTERFACE XSPIP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XSPIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE XSPIP
           CLASS XSPIA
<<         INTERFACE XPD EXPANDS XSPIP USING XSPIA XSPIB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM XSPIM.
