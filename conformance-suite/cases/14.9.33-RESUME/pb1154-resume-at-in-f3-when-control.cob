      *>--- conformance-case
      *> id: pb1154-resume-at-in-f3-when-control
      *> rules: [SR-14.9.33.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb1154-resume-at-in-f3-when:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154F-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-SIZE
               RESUME NEXT STATEMENT
           END-PERFORM.
       DONE.
           DISPLAY "DONE".
           STOP RUN.
