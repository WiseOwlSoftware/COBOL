      *>--- conformance-case
      *> id: usage-pointer-to-type-below-a-typedef
      *> rules: [2002-SR-13.16.58.2-17, 2014-SR-13.18.60.2-18,
      *>    SR-13.18.60.3-18]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage-pointer-to-type-below-a-typedef-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR18 (§2014:13.18.60.2 SR18, §2002:13.16.58.2
      *> SR17): "If type-name-1 is specified, the TYPEDEF clause shall
      *> be specified for the subject of the entry."
      *> P is subordinate to a type declaration with the STRONG phrase,
      *> where a pointer may stand, but the TYPEDEF clause is there for
      *> T1, not for P. Fails if a compiler asks only whether the entry
      *> stands in a type declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310UP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2 TYPEDEF STRONG.
           05  F PIC X.
       01  T1 TYPEDEF STRONG.
<<         05  P USAGE POINTER TO T2.
       01  R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P OF R TO NULL.
           IF P OF R = NULL
               DISPLAY "NULL"
           END-IF.
           STOP RUN.
