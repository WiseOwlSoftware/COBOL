*>--- conformance-case
*> id: pb9146-invoke-returning-into-longer-slice
*> rules: [SR-14.9.23.3-5, 2014-SR-14.9.22.2-5, 2002-SR-14.7.2.2-p2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> The returning item has 2 positions and the slice that receives it 4, so their PICTURE clauses are not the same (14.8.3.3).
IDENTIFICATION DIVISION.
CLASS-ID. C9146T INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. RX.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(2).
PROCEDURE DIVISION RETURNING R.
    MOVE "ab" TO R.
END METHOD RX.
END FACTORY.
END CLASS C9146T.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146TM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C9146T.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE C9146T "RX" RETURNING X (1:4)
    STOP RUN.
END PROGRAM N9146TM.
