*>--- conformance-case
*> id: max_min_leftmost_tie
*> rules: [RV-15.59.4-2, FMT-15.59.2, FMT-15.63.2, RV-15.6-T21.53,
*>    RV-15.6-T21.57, 2014-RV-15.55.3-2, 2014-FMT-15.55.1,
*>    2014-FMT-15.59.1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> ISO §2023:15.59 MAX / §2023:15.63 MIN — the leftmost-tie returned-value rule and the { argument-1 } …
      *> repetition both general formats declare (§2023:15.59.2, §2023:15.63.2).
      *> §2023:15.59.4 RV1: comparisons follow §2023:8.8.4.2 simple relation conditions, so alphanumeric operands
      *> of unequal size compare as if the shorter were space-padded — "AB " and "AB" are EQUAL.
      *> §2023:15.59.4 RV2: "the content of the argument-1 returned is the leftmost argument-1 having that
      *> value." §2023:15.59.4 RV3: "the size of the returned value is the same as the size of the selected
      *> argument-1." So MAX("AB " "AB") selects the 3-char leftmost, MAX("AB" "AB ") the 2-char one,
      *> and a tie AWAY from first position (MAX("A" "B " "B")) selects position 2 (size 2).
      *> FUNCTION LENGTH proves each selected size; the integer legs prove the … repetition with three
      *> arguments through both functions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXMINTIE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
*> The sequence is named, so no order rests on the native one.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
SPECIAL-NAMES.
    ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L   PIC 9.
       01 I2  PIC 99.
       01  L-E PIC X.
       01  I2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(FUNCTION MAX("AB " "AB")) TO L
           MOVE L TO L-E
           DISPLAY "L1=" L-E
           MOVE FUNCTION LENGTH(FUNCTION MAX("AB" "AB ")) TO L
           MOVE L TO L-E
           DISPLAY "L2=" L-E
           MOVE FUNCTION LENGTH(FUNCTION MAX("A" "B " "B")) TO L
           MOVE L TO L-E
           DISPLAY "L3=" L-E
           DISPLAY "C1=[" FUNCTION MAX("AB " "AB") "]"
           MOVE FUNCTION MAX(11 3 7) TO I2
           MOVE I2 TO I2-E
           DISPLAY "MX=" I2-E
           MOVE FUNCTION MIN(11 3 7) TO I2
           MOVE I2 TO I2-E
           DISPLAY "MN=" I2-E
           STOP RUN.
