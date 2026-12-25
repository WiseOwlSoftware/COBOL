*>--- conformance-case
*> id: apply_commit_leaves_linage_items_of_other_files_alone
*> rules: [SR-12.4.6.3.3-9, SR-12.4.6.3.3-10]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-37, A.4.3, A.4.11]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR9 limits the sections of the data items of the LINAGE clause "When file descriptions are subject to an
*> APPLY COMMIT clause", and SR10 bars the BASED clause from the items of those files. Here F alone is subject to one. The
*> LINAGE item of P stands in the file section, in the record of AUX, and that of Q has the BASED clause: both are legal.
*> The page of P has 2 lines and that of Q 3. Each file writes two lines after advancing one: the counter goes from 1 to 2
*> and, for the second line, to 3 in Q and to the first line of the next page in P.
*> Fails if either rule is applied to the file descriptions that no APPLY COMMIT clause names.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12ACO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12ACOF.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT AUX ASSIGN TO "M12ACOA.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT P ASSIGN TO "M12ACOP.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT Q ASSIGN TO "M12ACOQ.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
FD AUX.
01 LN PIC 99.
FD P LINAGE IS LN LINES.
01 P-REC PIC X(4).
FD Q LINAGE IS LB LINES.
01 Q-REC PIC X(4).
WORKING-STORAGE SECTION.
01 LB PIC 99 BASED.
01 THREE PIC 99 VALUE 3.
01 E PIC 9.
01 X REDEFINES E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    SET ADDRESS OF LB TO ADDRESS OF THREE
    OPEN OUTPUT F AUX
    MOVE 2 TO LN
    OPEN OUTPUT P Q
    MOVE "LINE" TO F-REC P-REC Q-REC
    WRITE F-REC
    WRITE P-REC AFTER ADVANCING 1 LINE
    WRITE P-REC AFTER ADVANCING 1 LINE
    WRITE Q-REC AFTER ADVANCING 1 LINE
    WRITE Q-REC AFTER ADVANCING 1 LINE
    MOVE LINAGE-COUNTER OF P TO E
    DISPLAY "ITEM IN THE FILE SECTION " X
    MOVE LINAGE-COUNTER OF Q TO E
    DISPLAY "BASED ITEM " X
    COMMIT
    CLOSE F AUX P Q
    STOP RUN.
