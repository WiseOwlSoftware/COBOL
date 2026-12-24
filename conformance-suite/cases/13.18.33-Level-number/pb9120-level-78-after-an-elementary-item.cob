*>--- conformance-case
*> id: pb9120-level-78-after-an-elementary-item
*> rules: [SR-13.18.33.3-5]
*> source-format: free
*> portable: unverified
*>---
*> ISO 13.18.33.3 SR5: "Data description entries in the working-storage section, local-storage section, and linkage section
*> shall have level-numbers 66, 77, 88, or 1 through 49." The 78 is the one mistake: F1 has no subordinate entry, so its
*> PICTURE is right. RefusalConsequenceTests holds the whole list of messages (kb/Work PB9120).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9120A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC1.
   05 F1 PIC X(3).
78 F2 VALUE 5.
01 AN PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    MOVE F1 TO AN.
    STOP RUN.
