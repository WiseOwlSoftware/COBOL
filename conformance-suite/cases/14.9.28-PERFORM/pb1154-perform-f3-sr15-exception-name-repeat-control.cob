      *>--- conformance-case
      *> id: pb1154-perform-f3-sr15-exception-name-repeat-control
      *> rules: [SR-14.9.28.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb1154-perform-f3-sr15-exception-name-repeat:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154B-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-SIZE
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
