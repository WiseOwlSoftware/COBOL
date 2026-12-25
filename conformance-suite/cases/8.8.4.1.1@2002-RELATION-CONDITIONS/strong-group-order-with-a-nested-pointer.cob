      *>--- conformance-case
      *> id: strong-group-order-with-a-nested-pointer
      *> rules: [2002-SR-8.8.4.1.1.2-4, 2014-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong-group-order-with-a-nested-pointer-control
      *>---
      *> §2002:8.8.4.1.1.2 SR4: "Strongly-typed group items that
      *> contain elementary items of class boolean, pointer, or
      *> object-reference may be compared only for equality or
      *> inequality." The pointer is the last item of a group within
      *> the typed group. Fails if only the first item, or only the
      *> items directly below the typed group, are asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRNEST.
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
<<         IF T1 > T2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
