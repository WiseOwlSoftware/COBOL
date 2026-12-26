      *>--- conformance-case
      *> id: usage-pointer-to-type-below-a-typedef-control
      *> rules: [2002-SR-13.16.58.2-17, 2014-SR-13.18.60.2-18,
      *>    SR-13.18.60.3-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of usage-pointer-to-type-below-a-typedef: the
      *> pointer P is described without the TO phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310UPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2 TYPEDEF STRONG.
           05  F PIC X.
       01  T1 TYPEDEF STRONG.
           05  P USAGE POINTER.
       01  R TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P OF R TO NULL.
           IF P OF R = NULL
               DISPLAY "NULL"
           END-IF.
           STOP RUN.
