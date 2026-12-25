      *>--- conformance-case
      *> id: pb1154-initialize-multi-in-f3-control
      *> rules: [SR-14.9.20.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb1154-initialize-multi-in-f3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154I-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               INITIALIZE N
           WHEN EC-SIZE
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "OK".
           STOP RUN.
