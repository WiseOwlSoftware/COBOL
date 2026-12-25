*>--- conformance-case
*> id: usage_bit_boolean_picture
*> rules: [SR-13.18.60.3-5, 2014-SR-13.18.60.2-5,
*>    2002-SR-13.16.58.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.60.3 SR5: "An elementary data item with usage bit
*> shall be specified only with a picture character-string that
*> describes a boolean data item."
*> The control of bit-usage-numeric-pic: the same program with
*> the violation removed (the picture of the bit item describes a
*> boolean item).
IDENTIFICATION DIVISION.
PROGRAM-ID. C5C006.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 1(4) USAGE BIT.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
