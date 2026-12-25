      *>--- conformance-case
      *> id: raise-null-object-control
      *> rules: [2002-SR-14.8.28.2-2, 2014-SR-14.9.28.2-2,
      *>    SR-14.9.29.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> raise-null-object:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSNUL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF O NOT = NULL
               RAISE O
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
