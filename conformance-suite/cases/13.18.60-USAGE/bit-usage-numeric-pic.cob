*>--- conformance-case
*> id: bit-usage-numeric-pic
*> rules: [SR-13.18.60.3-5, 2014-SR-13.18.60.2-5,
*>    2002-SR-13.16.58.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: usage_bit_boolean_picture
*> source-format: free
*>---
*> ISO 13.18.60.4 SR5: USAGE BIT requires a boolean PICTURE (symbol 1 only).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB04.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 9(4) USAGE BIT. *> <<
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
