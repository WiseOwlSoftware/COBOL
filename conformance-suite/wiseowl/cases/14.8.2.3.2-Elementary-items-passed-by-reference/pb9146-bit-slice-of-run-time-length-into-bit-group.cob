*>--- conformance-case
*> id: pb9146-bit-slice-of-run-time-length-into-bit-group
*> rules: [GR-14.8.2.3.2-L2.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> "A bit group item matches an elementary bit data item described with the same number of boolean positions" (14.8.2.3.2). The length
*> of this slice is a data item, so its number of positions is not known at compile time, when the rule applies (14.8.1).
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146ZM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 99 VALUE 8.
01 Y PIC 1(16) USAGE BIT VALUE B"1111000010100011".
PROCEDURE DIVISION.
MAIN-P.
    CALL "N9146ZS" AS NESTED USING Y (9:N)
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146ZS.
DATA DIVISION.
LINKAGE SECTION.
01 A GROUP-USAGE BIT.
   05 A1 PIC 1(4).
   05 A2 PIC 1(4).
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY A1
    GOBACK.
END PROGRAM N9146ZS.
END PROGRAM N9146ZM.
