      *>--- conformance-case
      *> id: pb7916_max_min_nested_index_function
      *> rules: [RV-15.59.1-T1.3, RV-15.63.1-T1.3, AR-15.3-5,
      *>    2014-RV-15.55-T1.3, 2014-RV-15.59-T1.3, 2002-GR-15.1-6,
      *>    2014-GR-15.2-6, GR-15.2-6, 2002-AR-15.2-4, 2014-AR-15.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7916. Table 1 gives Index for Index
      *> (§2023:15.59.1, §2023:15.63.1; §2002:15.47, §2002:15.51),
      *> and an index function is of the class and category index
      *> (§2023:15.2 GR6, §2002:15.1 GR6), so MAX whose argument is MIN
      *> of index data items is an index function too, wherever that
      *> argument stands. Its value may be compared with an index data
      *> item (§2023:8.8.4.2.10, §2002:8.8.4.1.1.8) and be the sending
      *> operand of SET.
      *> IX1 is occurrence 2 and IX2 occurrence 5. The implementor
      *> gives the value of each (§2002:13.16.58.3 GR9), so which is the
      *> greater is not known here: the relation IX1 > IX2 tells it, and
      *> the functions, which compare by the rules of simple conditions,
      *> must agree with it. MIN (IX2 IX2) and MAX (IX2 IX2) are IX2.
      *> Every reference is refused where the inner function is taken
      *> for a numeric one, since the arguments then disagree in class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7916NEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY XI.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 HI USAGE INDEX.
       01 LO USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEFGHI" TO T
           SET XI TO 2
           SET IX1 TO XI
           SET XI TO 5
           SET IX2 TO XI
           IF IX1 > IX2
             SET HI TO IX1
             SET LO TO IX2
           ELSE
             SET HI TO IX2
             SET LO TO IX1
           END-IF
           IF FUNCTION MAX (FUNCTION MIN (IX2 IX2) IX1) = HI
             DISPLAY "MAX FIRST OK" ELSE DISPLAY "MAX FIRST BAD"
           END-IF
           IF FUNCTION MAX (IX1 FUNCTION MIN (IX2 IX2)) = HI
             DISPLAY "MAX LAST OK" ELSE DISPLAY "MAX LAST BAD"
           END-IF
           IF FUNCTION MIN (FUNCTION MAX (IX2 IX2) IX1) = LO
             DISPLAY "MIN FIRST OK" ELSE DISPLAY "MIN FIRST BAD"
           END-IF
           IF FUNCTION MIN (FUNCTION MAX (IX1 IX1)
             FUNCTION MAX (IX2 IX2)) = LO
             DISPLAY "MIN BOTH OK" ELSE DISPLAY "MIN BOTH BAD"
           END-IF
           STOP RUN.
