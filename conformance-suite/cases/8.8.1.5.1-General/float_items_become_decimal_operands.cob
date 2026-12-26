      *>--- conformance-case
      *> id: float_items_become_decimal_operands
      *> rules: [GR-8.8.1.5.1-p2, 2014-GR-8.8.1.5-p2, GR-8.8.1.5.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.5.1: "The mechanisms for conversion of data items
      *> described with a usage of float-short, float-long, or
      *> float-extended into standard-decimal intermediate data items
      *> are defined by the implementor." The implementor chooses which
      *> value an item gives. He does not choose that the conversion
      *> gives a standard-decimal intermediate data item, and its value
      *> is a decimal number of at most 34 digits.
      *> Under ARITHMETIC IS STANDARD-DECIMAL each item takes the values
      *> I / 7 for I from 1 to 2000; a value out of the range of its
      *> usage is skipped. For the converted value D, whatever it is, D
      *> * 10 has the same digits, so that product and its division by
      *> 10 are exact and the difference from D is 0. For D between 1
      *> and 9 there are at most 33 decimal places, so D + 0.1 is exact
      *> too, and taking away D and 0.1 leaves 0.
      *> Fails if a compiler has no conversion for one of the usages, or
      *> computes with the item in binary floating point: many of the
      *> 2000 values then leave a difference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTID.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FS USAGE FLOAT-SHORT.
       01 FL USAGE FLOAT-LONG.
       01 FX USAGE FLOAT-EXTENDED.
       01 I PIC 9(4).
       01 BAD-S PIC 9(4) VALUE 0.
       01 BAD-L PIC 9(4) VALUE 0.
       01 BAD-X PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2000
               COMPUTE FS = I / 7
                 ON SIZE ERROR CONTINUE
                 NOT ON SIZE ERROR
                   IF (FS * 10) / 10 - FS NOT = 0
                       ADD 1 TO BAD-S
                   END-IF
                   IF FS > 1 AND FS < 9
                       IF FS + 0.1 - FS - 0.1 NOT = 0
                           ADD 1 TO BAD-S
                       END-IF
                   END-IF
               END-COMPUTE
               COMPUTE FL = I / 7
                 ON SIZE ERROR CONTINUE
                 NOT ON SIZE ERROR
                   IF (FL * 10) / 10 - FL NOT = 0
                       ADD 1 TO BAD-L
                   END-IF
                   IF FL > 1 AND FL < 9
                       IF FL + 0.1 - FL - 0.1 NOT = 0
                           ADD 1 TO BAD-L
                       END-IF
                   END-IF
               END-COMPUTE
               COMPUTE FX = I / 7
                 ON SIZE ERROR CONTINUE
                 NOT ON SIZE ERROR
                   IF (FX * 10) / 10 - FX NOT = 0
                       ADD 1 TO BAD-X
                   END-IF
                   IF FX > 1 AND FX < 9
                       IF FX + 0.1 - FX - 0.1 NOT = 0
                           ADD 1 TO BAD-X
                       END-IF
                   END-IF
               END-COMPUTE
           END-PERFORM
           IF BAD-S = 0 DISPLAY "SHORT DECIMAL"
           ELSE DISPLAY "SHORT NOT DECIMAL" END-IF
           IF BAD-L = 0 DISPLAY "LONG DECIMAL"
           ELSE DISPLAY "LONG NOT DECIMAL" END-IF
           IF BAD-X = 0 DISPLAY "EXTENDED DECIMAL"
           ELSE DISPLAY "EXTENDED NOT DECIMAL" END-IF
           STOP RUN.
       END PROGRAM FLTID.
