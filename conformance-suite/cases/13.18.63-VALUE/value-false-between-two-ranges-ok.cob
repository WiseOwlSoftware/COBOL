      *>--- conformance-case
      *> id: value-false-between-two-ranges-ok
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>    2002-SR-13.16.61.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of value-false-in-the-second-range: 5 lies in
      *> neither range.
      *> SET ... TO FALSE places literal-4 in the conditional variable
      *> (§2023:14.9.39.4 GR7), and the condition is false then.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VZC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CV PIC 9 VALUE 7.
           88  CN VALUES 1 THRU 3, 6 THRU 8
               WHEN SET TO FALSE IS 5.
       PROCEDURE DIVISION.
       MAIN-P.
           IF CN DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           SET CN TO FALSE.
           IF CV = 5 DISPLAY "FIVE".
           IF CN DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           STOP RUN.
