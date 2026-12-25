      *>--- conformance-case
      *> id: value_national_range_in_a_known_sequence
      *> rules: [2002-SR-13.16.61.2-18, 2014-SR-13.18.63.2-21,
      *>    SR-13.18.63.3-26, 2002-SR-13.16.61.2-19,
      *>    2014-SR-13.18.63.2-22, SR-13.18.63.3-27, 2002-SR-13.16.61.2-5, 2014-SR-13.18.63.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of g2-value-sr18-thru-nat and g2-value-sr19-false-nat.
      *> The alphabet NAT is defined by its literals, so the collating
      *> sequence of the range is known: A is before C, and the FALSE
      *> value D is not in the range A to C. B is in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VRNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT FOR NATIONAL IS N"A" N"B" N"C" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN PIC N.
           88 N-MID VALUE N"A" THRU N"C" IN NAT
              WHEN SET TO FALSE N"D".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"B" TO NN.
           IF N-MID DISPLAY "IN THE RANGE" END-IF.
           SET N-MID TO FALSE.
           IF N-MID DISPLAY "WRONG" ELSE DISPLAY "FALSE" END-IF.
           STOP RUN.
