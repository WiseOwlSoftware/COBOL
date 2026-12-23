*>--- conformance-case
*> id: usage_pointer_to_type_declared_later
*> rules: [FMT-13.18.60.2, GR-13.18.60.4-23, 2002-FMT-13.16.58.1,
*>    2002-GR-13.16.58.3-15, 2014-FMT-13.18.60.1, 2014-GR-13.18.60.3-22]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> 13.18.60.4 GR23 (2002 13.16.58.3 GR15, 2014 13.18.60.3 GR22): "If type-name-1 is specified, this data item is a
*> restricted data-pointer." The type declaration may follow the entry that names it: no rule orders the two. P takes the
*> address of A, whose type it names, and B, based, then shows the content of A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PTRLAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PT TYPEDEF USAGE POINTER TO LATER.
01 LATER TYPEDEF STRONG.
   05 X PIC X(3).
01 A TYPE LATER.
01 B TYPE LATER BASED.
01 P TYPE PT.
PROCEDURE DIVISION.
    MOVE "abc" TO X OF A
    SET P TO ADDRESS OF A
    SET ADDRESS OF B TO P
    DISPLAY X OF B
    STOP RUN.
