      *>--- conformance-case
      *> id: usage-program-pointer-to-below-a-typedef-control
      *> rules: [2002-SR-13.16.58.2-18, 2014-SR-13.18.60.2-19,
      *>    SR-13.18.60.3-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of usage-program-pointer-to-below-a-typedef: the
      *> program-pointer PP is described without the TO phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310PCT IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM M1310PCT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310PCP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM M1310PCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05  PP USAGE PROGRAM-POINTER.
       01  R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP OF R TO NULL.
           IF PP OF R = NULL
               DISPLAY "NULL"
           END-IF.
           STOP RUN.
       END PROGRAM M1310PCP.
