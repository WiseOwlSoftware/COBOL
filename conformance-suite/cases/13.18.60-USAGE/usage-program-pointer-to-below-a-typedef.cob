      *>--- conformance-case
      *> id: usage-program-pointer-to-below-a-typedef
      *> rules: [2002-SR-13.16.58.2-18, 2014-SR-13.18.60.2-19,
      *>    SR-13.18.60.3-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage-program-pointer-to-below-a-typedef-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR19 (§2014:13.18.60.2 SR19, §2002:13.16.58.2
      *> SR18): "If program-prototype-name-1 is specified, the TYPEDEF
      *> clause shall be specified for the subject of the entry."
      *> PP is subordinate to a type declaration with the STRONG
      *> phrase, where a program-pointer may stand, but the TYPEDEF
      *> clause is there for T1, not for PP. Fails if a compiler asks
      *> only whether the entry stands in a type declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310PT IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM M1310PT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310PP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM M1310PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
<<         05  PP USAGE PROGRAM-POINTER TO M1310PT.
       01  R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP OF R TO NULL.
           IF PP OF R = NULL
               DISPLAY "NULL"
           END-IF.
           STOP RUN.
       END PROGRAM M1310PP.
