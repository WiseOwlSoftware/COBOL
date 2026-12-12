*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: format_odo_count_in_local_storage_unsupported
*> rules: [2002-GR-13.16.22.3-3]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.16.22.3 GR3 (13.18.24.4 GR3): "Elementary data description entries of the selected record description entry are used to determine the data items to be formatted."
*> The occurrences of a table whose size depends on a data item are as many as that data item's value (13.16.36.3 GR7). A WRITE reads the data item through the
*> file's registration, which sees the working-storage section and not the local-storage section (docs/conformance/5/A.4.8.md), so a record whose table depends
*> on a local-storage item is refused by name, COBOL7344. The same record with the data item in working-storage is formatted:
*> format_odo_table_count_outside_record_2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. FODOLS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FODOLS.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC.
    05 F-ITEM PIC X OCCURS 1 TO 9 TIMES DEPENDING ON LS-COUNT.
LOCAL-STORAGE SECTION.
01 LS-COUNT PIC 9.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: format_external_representation
*> rules: [GR-13.18.24.4-10, 2002-GR-13.16.22.3-10, DOC-A.1-84]
*> accept: [2002]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> The representation the FORMAT clause produces is the implementor's to specify (13.18.24.4 GR10; Annex A.1 item 84, required documentation, docs/conformance/7/DOC-A.1-84.md).
*> WiseOwl COBOL: a selected item is text: a signed numeric item is its sign, + or - (GR8: "Signs are presented as SIGN IS LEADING SEPARATE"), and its unscaled
*> digits zero-filled to the digits its representation can hold (PICTURE S9(4) COMP holds 32768, five digits; S9(5)V99 COMP-3 seven digits, no decimal point);
*> a character item is itself. The record below is 6 + 5 + 3 + 6 + 8 characters: the file read without the FORMAT clause shows them.
IDENTIFICATION DIVISION.
PROGRAM-ID. FREP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "frep.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT G ASSIGN TO "frep.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
01 F-REC.
    05 F-TEXT   PIC X(6).
    05 F-ZONED  PIC S9(4).
    05 F-UNSIGN PIC 9(3).
    05 F-BIN    PIC S9(4) COMP.
    05 F-PACK   PIC S9(5)V99 COMP-3.
FD G RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
01 G-REC PIC X(100).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "ALPHA" TO F-TEXT.
    MOVE -12 TO F-ZONED.
    MOVE 7 TO F-UNSIGN.
    MOVE -300 TO F-BIN.
    MOVE -1234.56 TO F-PACK.
    WRITE F-REC.
    CLOSE F.
    OPEN INPUT G.
    READ G.
    DISPLAY "[" G-REC(1:30) "]".
    CLOSE G.
    GOBACK.
END PROGRAM FREP.
