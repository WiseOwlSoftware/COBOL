      *>--- conformance-case
      *> id: suite14_one_national_value_of_space
      *> rules: [GR-8.1.2-p14, 2014-GR-8.1.1-p14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.1.1 p14: "There shall be a single national coded
      *> character value used for the figurative constant SPACE, for
      *> space filling of national data items, and corresponding to
      *> the picture editing symbol 'B'."
      *> A national item with the value SPACE is compared with the
      *> fill of a longer national item and with the B insertion of a
      *> national-edited one. The value itself is the implementor's
      *> and is not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ONENV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SP PIC N VALUE SPACE.
       01 FIL PIC N(3).
       01 ED-B PIC NBN.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"A" TO FIL
           MOVE N"AB" TO ED-B
           IF FIL (2:1) = SP AND FIL (3:1) = SP
               DISPLAY "FILL IS SPACE"
           ELSE DISPLAY "FILL IS NOT SPACE" END-IF
           IF ED-B (2:1) = SP
               DISPLAY "B IS SPACE"
           ELSE DISPLAY "B IS NOT SPACE" END-IF
           IF ED-B (1:1) = N"A" AND ED-B (3:1) = N"B"
               DISPLAY "B STANDS BETWEEN"
           ELSE DISPLAY "B IS MISPLACED" END-IF
           STOP RUN.
