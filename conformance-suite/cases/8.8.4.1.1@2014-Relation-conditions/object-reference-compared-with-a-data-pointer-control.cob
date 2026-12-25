      *>--- conformance-case
      *> id: object-reference-compared-with-a-data-pointer-control
      *> rules: [2002-SR-8.8.4.1.1.2-5, 2014-SR-8.8.4.1.1.2-5,
      *>    SR-8.8.4.2.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of object-reference-compared-with-a-data-pointer:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJPTR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 O2 USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET O TO NULL.
           SET O2 TO NULL.
           SET P TO NULL.
           IF O = O2
               DISPLAY "SAME"
           END-IF.
           DISPLAY "OK".
           STOP RUN.
