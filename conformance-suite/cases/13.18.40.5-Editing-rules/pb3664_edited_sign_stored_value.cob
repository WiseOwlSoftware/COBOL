      *>--- conformance-case
      *> id: pb3664_edited_sign_stored_value
      *> rules: [GR-13.18.40.5-5, GR-13.18.40.5-6, GR-14.9.25.4-6,
      *>    2014-GR-13.18.40.4-5, 2014-GR-13.18.40.4-6,
      *>    2002-GR-13.16.38.4-5, 2002-GR-13.16.38.4-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3664.
      * kb/Work PB3664 - the editing sign follows the value the
      * receiver ENDS UP HOLDING, never the sending value.
      * 13.18.40.5 rule 5: "Table 8, Results of fixed insertion
      * editing, shows the character(s) produced by an editing sign
      * control symbol, depending on the value of the data item" -
      * Table 8's first column is "Positive or zero value". 14.9.25.4
      * rule 6 sends a numeric-edited receiver to 14.6.8.2 rule 5,
      * "further alignment, zero fill or truncation, and transfer of
      * digits take place as described in the general rules and
      * editing rules in 13.18.40", so a sending -0.001 moved into an
      * item with two fraction digits stores ZERO (8.8.4.2.4 says the
      * same of comparisons: "Zero is considered a unique value
      * regardless of the sign").
      *
      *   S  PIC S9V999 VALUE -0.001, moved to each edited item:
      *        -9.99  -> " 0.00"    +9.99 -> "+0.00"
      *        9.99CR -> "0.00  "   9.99DB -> "0.00  "
      *        --9.99 -> "  0.00"   ++9.99 -> " +0.00"
      *   T  PIC S9(3) VALUE -100 into two integer digits holds 00:
      *        -99 -> " 00"   99- -> "00 "   99CR -> "00  "
      *   U  PIC S9V999 VALUE -0.012 keeps its sign (value -0.01):
      *        -9.99 -> "-0.01"   9.99CR -> "0.01CR"
      *   V  the same value through a signed numeric (S9V99) gives
      *        the same image as the direct move.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S            PIC S9V999 VALUE -0.001.
       01  T            PIC S9(3)  VALUE -100.
       01  U            PIC S9V999 VALUE -0.012.
       01  N            PIC S9V99.
       01  E1           PIC -9.99.
       01  E2           PIC +9.99.
       01  E3           PIC 9.99CR.
       01  E4           PIC 9.99DB.
       01  E5           PIC --9.99.
       01  E6           PIC ++9.99.
       01  E7           PIC -99.
       01  E8           PIC 99-.
       01  E9           PIC 99CR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE S TO E1 E2 E3 E4 E5 E6
           DISPLAY "S [" E1 "][" E2 "][" E3 "][" E4 "][" E5 "][" E6 "]"
           MOVE T TO E7 E8 E9
           DISPLAY "T [" E7 "][" E8 "][" E9 "]"
           MOVE U TO E1 E3
           DISPLAY "U [" E1 "][" E3 "]"
           MOVE S TO N
           MOVE N TO E1
           DISPLAY "V [" E1 "]"
           MOVE S TO E1
           DISPLAY "V [" E1 "]"
           STOP RUN.
