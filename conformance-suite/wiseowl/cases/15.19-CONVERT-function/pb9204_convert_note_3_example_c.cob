*>--- conformance-case
*> id: pb9204_convert_note_3_example_c
*> rules: [RV-15.19.4-4, AR-15.19.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-CONVERT-NOTE-3 (docs/conformance/3), example
*> c: the note gives "E0" for PIC 111 VALUE B"101" under ANY NAT HEX, which no
*> rule gives. Line 1: the item has no USAGE clause, so it is of usage display
*> and its three characters 1, 0, 1 are the bytes 31 30 31; 15.19.4 RV4 pads to
*> a whole national character. Line 2: of usage bit it is the bits 101, padded
*> to A000. Line 3 is example c's result for the bits 111, with the padding.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9204B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 111 VALUE B"101".
01 B PIC 111 USAGE BIT VALUE B"101".
01 C PIC 111 USAGE BIT VALUE B"111".
PROCEDURE DIVISION.
MAIN-1.
    DISPLAY FUNCTION CONVERT(D ANY NAT HEX)
    DISPLAY FUNCTION CONVERT(B ANY NAT HEX)
    DISPLAY FUNCTION CONVERT(C ANY NAT HEX)
    STOP RUN.
