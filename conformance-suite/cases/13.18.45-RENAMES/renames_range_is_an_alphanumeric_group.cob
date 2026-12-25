*>--- conformance-case
*> id: renames_range_is_an_alphanumeric_group
*> rules: [GR-13.18.45.4-2, 2014-GR-13.18.45.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.45.4 GR2: "When the THROUGH phrase is specified, data-name-1
*> defines an alphanumeric group item that includes all elementary items
*> starting with data-name-2 (if data-name-2 is an elementary item) or the
*> first elementary item in data-name-2 (if data-name-2 is a group item)"
*> The rule is §2014:13.18.45.3 GR2.
*> The range starts with a group whose first item is numeric. A MOVE to a
*> group is an alphanumeric move without conversion, so XY and five spaces
*> fill the range, the numeric item too; a compiler that gives the range
*> the category of its first item, or moves item by item, gives zeros. A
*> numeric literal of the same digits compared with it is not needed: the
*> comparison with "0420" is one of characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. RENALNG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R.
    05  A PIC X VALUE "<".
    05  G.
        10  B PIC 9(3) VALUE 42.
        10  C PIC 99 VALUE 7.
    05  D PIC X(2) VALUE "ZZ".
    05  Z PIC X VALUE ">".
66  RN RENAMES G THRU D.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "[" RN "]"
    IF RN = "04207ZZ" DISPLAY "SAME CHARACTERS" ELSE DISPLAY "OTHER CHARACTERS" END-IF
    MOVE "XY" TO RN
    DISPLAY "[" R "]"
    MOVE ALL "7" TO RN
    DISPLAY "[" R "]"
    STOP RUN.
