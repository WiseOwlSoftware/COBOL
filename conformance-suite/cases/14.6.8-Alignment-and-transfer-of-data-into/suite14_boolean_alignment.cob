      *>--- conformance-case
      *> id: suite14_boolean_alignment
      *> rules: [GR-14.6.8.6-p1, 2014-GR-14.6.8.5-p1, 2002-GR-14.5.8-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.8.5: "The data in the sending operand is
      *> transferred, after any necessary conversion, into the
      *> corresponding boolean positions of the receiving data item,
      *> with zero fill or truncation to the right, as required. If the
      *> JUSTIFIED clause is specified for the receiving item,
      *> alignment differs as specified in 13.18.32, JUSTIFIED clause."
      *> Each result is compared with a boolean literal of the size of
      *> the item ("a comparison of their boolean value, regardless of
      *> their usage", §2014:8.8.4.1.1.4); no boolean item is
      *> displayed.
      *> B"101" to six positions, 101000; to two, 10. JUSTIFIED: to
      *> six, 000101; to two, 01 (§2014:13.18.32.3 GR1, GR2). The usage
      *> bit item B6 and the usage display item D6 give the same, and a
      *> six-position sender of one usage is converted to the other.
      *> N6 and N2 are of usage national: the fill is the boolean zero
      *> there too, not a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BOOAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S3 PIC 1(3) USAGE DISPLAY VALUE B"101".
       01  D6 PIC 1(6) USAGE DISPLAY.
       01  D2 PIC 1(2) USAGE DISPLAY.
       01  J6 PIC 1(6) USAGE DISPLAY JUSTIFIED RIGHT.
       01  J2 PIC 1(2) USAGE DISPLAY JUSTIFIED RIGHT.
       01  B6 PIC 1(6) USAGE BIT.
       01  B2 PIC 1(2) USAGE BIT.
       01  C6 PIC 1(6) USAGE BIT.
       01  N6 PIC 1(6) USAGE NATIONAL.
       01  N2 PIC 1(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE S3 TO D6 D2 J6 J2 B6 B2
           IF D6 = B"101000"
               DISPLAY "DISPLAY FILL OK"
           ELSE
               DISPLAY "DISPLAY FILL ?"
           END-IF
           IF D2 = B"10"
               DISPLAY "DISPLAY TRUNCATION OK"
           ELSE
               DISPLAY "DISPLAY TRUNCATION ?"
           END-IF
           IF J6 = B"000101"
               DISPLAY "JUSTIFIED FILL OK"
           ELSE
               DISPLAY "JUSTIFIED FILL ?"
           END-IF
           IF J2 = B"01"
               DISPLAY "JUSTIFIED TRUNCATION OK"
           ELSE
               DISPLAY "JUSTIFIED TRUNCATION ?"
           END-IF
           IF B6 = B"101000"
               DISPLAY "BIT FILL OK"
           ELSE
               DISPLAY "BIT FILL ?"
           END-IF
           IF B2 = B"10"
               DISPLAY "BIT TRUNCATION OK"
           ELSE
               DISPLAY "BIT TRUNCATION ?"
           END-IF
           MOVE B"110010" TO D6
           MOVE D6 TO C6
           IF C6 = B"110010"
               DISPLAY "CONVERSION OK"
           ELSE
               DISPLAY "CONVERSION ?"
           END-IF
           MOVE S3 TO N6 N2
           IF N6 = B"101000"
               DISPLAY "NATIONAL FILL OK"
           ELSE
               DISPLAY "NATIONAL FILL ?"
           END-IF
           IF N2 = B"10"
               DISPLAY "NATIONAL TRUNCATION OK"
           ELSE
               DISPLAY "NATIONAL TRUNCATION ?"
           END-IF
           STOP RUN.
