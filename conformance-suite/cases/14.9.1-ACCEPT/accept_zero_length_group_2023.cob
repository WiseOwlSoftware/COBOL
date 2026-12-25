*>--- conformance-case
*> id: accept_zero_length_group_2023
*> rules: [GR-14.9.1.4-4]
*> accept: {from: 2023}
*> stdin: accept_zero_length_group_2023.in
*> source-format: free
*>---
*> §2023:14.9.1.4 GR4b: "If identifier-1 references a zero-length item, all the characters of the transferred data are
*> ignored." The group has no occurrence when the ACCEPT statement is executed, and the input holds a line for it.
*> The other parts of GR4 rest on the size of a transfer, which is the implementor's (GR2), so they are not here.
*> Fails if a character of the input is stored in the items beside the group, or if the group is given a length.
*> (The occurrences are not read afterwards: §2023:13.18.38.4 GR7 makes their content undefined while N is 0.)
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCZLEN23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
01 B4 PIC X(3) VALUE "ABC".
01 G.
   05 C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
01 AF PIC X(3) VALUE "XYZ".
PROCEDURE DIVISION.
MAIN-P.
    MOVE 5 TO N
    MOVE "-----" TO G
    MOVE 0 TO N
    ACCEPT G
    IF N = 0 DISPLAY "N KEPT" ELSE DISPLAY "N CHANGED" END-IF
    DISPLAY "[" G "]"
    DISPLAY B4 AF
    STOP RUN.
