*>--- conformance-case
*> id: pb4559_initialize_two_categories_to_value
*> rules: [GR-14.9.20.4-2, 2014-GR-14.9.19.3-2]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4559, PB4613. Fails on the fault that record is of: INITIALIZE ... ALPHANUMERIC ALPHABETIC TO VALUE (more than
*> one category-name) is refused: 'unexpected ALPHABETIC, expecting VALUE'.
*> The program is legal and prints `[ABCD99]`: X1 and A1 (categories alphanumeric and alphabetic) are set to their VALUE, N1
*> (numeric, not named) is not a receiving operand and keeps 99.
*> §2023:14.9.20.2: the general format `[ { ALL | category-name } TO VALUE ]`, where category-name is the list ALPHABETIC ...
*> PROGRAM-POINTER enclosed in braces WITH choice indicators (rendered from the printed page, 2023 PDF page 667;
*> §2023:5.2.6.4: "When enclosed by braces, one or more of the alternatives contained within the choice indicators shall be
*> specified".
*> §2023:14.9.20.4 2): "If ALL is specified in the VALUE phrase it is as if all of the categories listed in category-name
*> were specified": category-name is a list.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4559FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R.
   05 X1 PIC X(2) VALUE "AB".
   05 A1 PIC A(2) VALUE "CD".
   05 N1 PIC 9(2) VALUE 12.
PROCEDURE DIVISION.
    MOVE "zz" TO X1
    MOVE "yy" TO A1
    MOVE 99 TO N1
    INITIALIZE R ALPHANUMERIC ALPHABETIC TO VALUE
    DISPLAY "[" R "]"
    STOP RUN.
