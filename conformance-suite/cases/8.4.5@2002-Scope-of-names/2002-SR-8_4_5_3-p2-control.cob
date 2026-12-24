      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p2-control
      *> rules: [2002-SR-8.4.5.3-p2, SR-8.4.6.4-p2, GR-8.3.2.2.17-p1,
      *>    2014-SR-8.4.5.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-8_4_5_3-p2: the two class definitions
      *> of the compilation group have different names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02C453C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALPHA.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ALPHA "SHOW".
           STOP RUN.
       END PROGRAM S02C453C.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALPHA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       SHOW-P.
           DISPLAY "FROM ALPHA".
       END METHOD SHOW.
       END FACTORY.
       END CLASS ALPHA.
       IDENTIFICATION DIVISION.
       CLASS-ID. OMEGA. END CLASS OMEGA.
