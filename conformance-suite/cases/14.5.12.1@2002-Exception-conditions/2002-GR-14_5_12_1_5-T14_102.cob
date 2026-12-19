      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_102
      *> rules: [2002-GR-14.5.12.1.5-T14.102]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: Under ARITHMETIC IS STANDARD, 10 ** 600 has an
      *> integer exponent outside 1-4, so its value is implementor-
      *> defined (8.8.1.3.6 GR2e). Whether the product leaves the
      *> 10**-999 through 10**1000 range and raises EC-SIZE-OVERFLOW
      *> therefore depends on the implementor. GnuCOBOL printed END and
      *> raised nothing. A portable overflow test needs operands whose
      *> value the text fixes, for example fixed-point values whose
      *> product exceeds the range.
      *> §2002:14.5.12.1.5 Table 14 row 102 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIZEOVF.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "START"
           COMPUTE X = 10 ** 600 * 10 ** 600
           DISPLAY "END"
           STOP RUN.
