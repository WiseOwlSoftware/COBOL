      *>--- conformance-case
      *> id: strong-group-order-with-a-nested-pointer-control
      *> rules: [2002-SR-8.8.4.1.1.2-4, 2014-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of strong-group-order-with-a-nested-pointer: the
      *> same groups compared for equality; every item is equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRNEST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-NEST TYPEDEF STRONG.
           05  N PIC 9.
           05  G.
               10  M PIC 9.
               10  P USAGE POINTER.
       01  T1 TYPE T-NEST.
       01  T2 TYPE T-NEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO N OF T1 M OF T1 N OF T2 M OF T2
           SET P OF T1 P OF T2 TO NULL
           IF T1 = T2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
