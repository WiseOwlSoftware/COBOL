*>--- conformance-case
*> id: pb1312-implied-picture-under-group-usage
*> rules: [GR-13.18.60.4-1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB1312 - an item that takes a picture-less usage from its group is described as the item that writes
*> the usage itself.
*>
*> ISO §2023:13.18.60.4 GR1: "If the USAGE clause is specified or implied at a group level, it applies only to
*> each elementary item in the group and not to the group itself." So A is a numeric item, as
*> `05 A USAGE BINARY-LONG VALUE "AB".` is, and the fault of its entry is §2023:13.18.63.3 SR2: the literals of a
*> numeric item's VALUE clause are numeric. The entry writes no PICTURE clause, so none is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1312A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-LONG.
   05 A VALUE "AB".
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
