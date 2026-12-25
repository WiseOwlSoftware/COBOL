*>--- conformance-case
*> id: pb4622_float_item_function_value_standard_decimal
*> rules: [RV-15.4.1-1, RV-15.7.4-1, RV-15.42.4-1, RV-15.59.4-1, RV-15.88.4-1, RV-15.60.4-1,
*>    FMT-15.59.2]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17]
*> source-format: free
*>---
      *> kb/Work PB4622 - under ARITHMETIC IS STANDARD-DECIMAL every function equals its equivalent arithmetic expression (15.4.1 r1:
      *> "the returned value shall equal the value of the equivalent arithmetic expression") and a floating-point item enters the
      *> standard-decimal intermediate data item through 8.8.1.5.1's conversion, which keeps 34 digits. Each item holds its literal
      *> exactly in the binary format its usage names, and no literal has more than 31 digits, so every value is exact:
      *>   DN  = -10000000000000000905969664, the binary64 value nearest -10 ** 25: ABS (DN) has the five low digits 69664.
      *>   F   = 6 - 2 ** -30 = 5.999999999068677425384521484375; FRACTION-PART is .999999999068677425384521484375,
      *>         .9999999990686774253 at 19 places.
      *>   C1  = 13421773 * 2 ** -27 = 0.100000001490116119384765625, a binary32 value; MAX of it alone is it.
      *>   A1  = 0.5 + 2 ** -30 = 0.500000000931322574615478515625, A2 = 0.25: their sum is 0.750000000931322574615478515625
      *>         and half of it 0.3750000004656612873077392578125.
      *>
      *> --check validated:
      *>   cite.py --check 15.4.1 "the returned value shall equal the value of the equivalent arithmetic expression" -> OK
      *>   cite.py --check 8.8.1.5.2 "If the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to the rules in 11.9.11" -> OK
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4622SDEC.
OPTIONS. ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X5   PIC 9(5).
01 R26  PIC S9(26).
01 R    PIC S9V9(19).
01 E26  PIC +9(26).
01 ER   PIC +9.9(19).
01 DN   USAGE FLOAT-BINARY-64 VALUE -10000000000000000905969664.
01 F    USAGE FLOAT-BINARY-64 VALUE 5.999999999068677425384521484375.
01 C1   USAGE FLOAT-BINARY-32 VALUE 0.100000001490116119384765625.
01 A1   USAGE FLOAT-BINARY-64 VALUE 0.500000000931322574615478515625.
01 A2   USAGE FLOAT-BINARY-64 VALUE 0.25.
01  X5-E PIC ZZZZ9.
PROCEDURE DIVISION.
    MOVE FUNCTION ABS (DN) TO X5
    MOVE X5 TO X5-E
    DISPLAY "A1 " X5-E
    COMPUTE R26 = FUNCTION ABS (DN)
    MOVE R26 TO E26
    DISPLAY "B1 " E26
    COMPUTE R = FUNCTION FRACTION-PART (F)
    MOVE R TO ER
    DISPLAY "C1 " ER
    COMPUTE R = FUNCTION MAX (C1)
    MOVE R TO ER
    DISPLAY "D1 " ER
    COMPUTE R = FUNCTION SUM (A1 A2)
    MOVE R TO ER
    DISPLAY "G1 " ER
    COMPUTE R = FUNCTION MEAN (A1 A2)
    MOVE R TO ER
    DISPLAY "G2 " ER
    STOP RUN.
END PROGRAM PB4622SDEC.
