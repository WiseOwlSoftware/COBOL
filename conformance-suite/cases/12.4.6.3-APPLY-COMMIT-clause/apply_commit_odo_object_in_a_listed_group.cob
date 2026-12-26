*>--- conformance-case
*> id: apply_commit_odo_object_in_a_listed_group
*> rules: [SR-12.4.6.3.3-8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR8: "Where there is a dependency of one data item upon another, the 01 or 77 level data items that
*> contain or refer to them shall each either or neither be specified in the list of identifiers". The table in T
*> depends on N, which the level 01 item G contains, so the clause names T and G; SR3 admits no item of level 05 there.
*> The ROLLBACK restores N to 3 and T to ABC, the values of the COMMIT.
*> Fails if the item N itself is looked for in the list: the program is then refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACODOG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON T G.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 N PIC 9 VALUE 3.
   05 F PIC X VALUE "F".
01 T.
   05 E PIC X OCCURS 1 TO 5 DEPENDING ON N.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABC" TO T
    COMMIT
    MOVE 5 TO N
    MOVE "ZZZZZ" TO T
    ROLLBACK
    DISPLAY T
    STOP RUN.
