*>--- conformance-case
*> id: type_index_an_index_name_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-5, 2014-AR-15.3-4, 2002-AR-15.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-index-an-index-name: the marked line holds the
*> nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists the types
*> of argument; Index: "An index data item shall be specified." II is one;
*> IX is an index-name, which is no data item and no other type of argument
*> of BYTE-LENGTH.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPINDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
    05 T PIC X OCCURS 9 INDEXED BY IX.
01 II USAGE INDEX.
PROCEDURE DIVISION.
MAIN-P.
    SET IX TO 2
    SET II TO IX
    IF FUNCTION BYTE-LENGTH(II) > 0 *> <<
        DISPLAY "TAKEN"
    END-IF
    STOP RUN.
