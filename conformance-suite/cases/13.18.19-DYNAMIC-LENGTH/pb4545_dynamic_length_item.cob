*>--- conformance-case
*> id: pb4545_dynamic_length_item
*> rules: [SR-13.18.19.3-1, GR-13.18.19.4-2, GR-8.5.1.10.4-p2, 2014-SR-13.18.19.2-1, 2014-GR-13.18.19.3-2,
*>    2014-GR-8.5.1.7.3-p2]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4545, PB4613. Fails on the fault that record is of: the DYNAMIC LENGTH clause is refused ("syntax error,
*> unexpected DYNAMIC").
*> The program is legal and prints `[HELLO]`.
*> §2023:13.18.19.1: "The DYNAMIC LENGTH clause specifies that the length of a data item can vary at runtime."
*> §2023:13.18.19.2 gives the format `DYNAMIC LENGTH [ dynamic-length-structure-name-1 ] [ LIMIT IS integer-1 ]`.
*> §2023:13.18.19.3 1): "The character-string specified in that PICTURE clause shall be one instance of the picture symbol
*> 'N', or 'X'." D is PIC X.
*> §2023:13.18.19.4 2): "Integer-1 specifies the maximum number of characters that can be contained by the subject of the
*> entry." The limit is 10.
*> §2023:8.5.1.10.4: "If a dynamic-length elementary item is a receiving operand and is not reference-modified, the new value
*> becomes the content of the item." D holds the five characters HELLO and is displayed as `[HELLO]`.
*> Dynamic-length elementary items are in ISO/IEC 1989:2014; §2023:E.3.3 17) records only a 2023 enhancement to them: "The
*> SET statement was enhanced to allow the setting of the length of a dynamic-length elementary item."
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4545FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X DYNAMIC LENGTH LIMIT IS 10.
PROCEDURE DIVISION.
    MOVE "HELLO" TO D
    DISPLAY "[" D "]"
    STOP RUN.
