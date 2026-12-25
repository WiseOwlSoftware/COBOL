      *>--- conformance-case
      *> id: repository-two-expansions-of-one-name-control
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of repository-two-expansions-of-one-name: the two
      *> specifiers of the name are identical, with the same actual
      *> parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. RTEBOXK.
       END CLASS RTEBOXK.
       IDENTIFICATION DIVISION.
       CLASS-ID. RTEBAGK.
       END CLASS RTEBAGK.
       IDENTIFICATION DIVISION.
       CLASS-ID. RTEHLDK USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS RTEHLDK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTEMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RTEBOXK
           CLASS RTEBAGK
           CLASS RTEHLDK
           CLASS RTEHK EXPANDS RTEHLDK USING RTEBOXK
           CLASS RTEHK EXPANDS RTEHLDK USING RTEBOXK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM RTEMNK.
