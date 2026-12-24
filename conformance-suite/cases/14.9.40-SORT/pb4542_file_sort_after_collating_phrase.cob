*>--- conformance-case
*> id: pb4542_file_sort_after_collating_phrase
*> rules: [GR-14.9.24.4-5, GR-14.9.40.4-5, GR-12.3.6.4-10, 2014-GR-12.3.5.3-10, 2014-GR-14.9.23.3-5, 2014-GR-14.9.36.3-5]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4542, PB4613. Fails on the fault that record is of: SORT/MERGE without COLLATING SEQUENCE reuses the alphabet of
*> the previous SORT/MERGE statement.
*> §2023:14.9.24.4 rule 5 (MERGE; 2014 and 2023) determines the collating sequence "at the beginning of the execution of the
*> MERGE statement": a) "First, the collating sequence established by the COLLATING SEQUENCE phrase, if specified, in this
*> MERGE statement", b) "Second, the collating sequences established as the program collating sequences." §2023:14.9.40.4
*> rule 5 b) says the same for SORT. With no PROGRAM COLLATING SEQUENCE clause, §2023:12.3.6.4 rule 10: "the initial program
*> collating sequences are the native alphanumeric collating sequence". The first MERGE orders by AL-REV (B before A); the
*> second has no phrase and orders by the native sequence (A before B).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4542FN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
ALPHABET AL-REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
SELECT F-A ASSIGN TO "mga.dat" ORGANIZATION IS SEQUENTIAL.
SELECT F-B ASSIGN TO "mgb.dat" ORGANIZATION IS SEQUENTIAL.
SELECT F-O ASSIGN TO "mgo.dat" ORGANIZATION IS SEQUENTIAL.
SELECT MF ASSIGN TO "mgs.tmp".
DATA DIVISION.
FILE SECTION.
FD F-A.
01 FA-REC PIC X.
FD F-B.
01 FB-REC PIC X.
FD F-O.
01 FO-REC PIC X.
SD MF.
01 MF-K PIC X.
WORKING-STORAGE SECTION.
01 WS-EOF PIC X.
PROCEDURE DIVISION.
MAIN-PARA.
OPEN OUTPUT F-A F-B
MOVE "A" TO FA-REC WRITE FA-REC
MOVE "B" TO FB-REC WRITE FB-REC
CLOSE F-A F-B
MERGE MF ON ASCENDING KEY MF-K COLLATING SEQUENCE IS AL-REV
USING F-A F-B GIVING F-O
PERFORM SHOW
MERGE MF ON ASCENDING KEY MF-K
USING F-A F-B GIVING F-O
PERFORM SHOW
STOP RUN.
SHOW.
MOVE "N" TO WS-EOF
OPEN INPUT F-O
PERFORM UNTIL WS-EOF = "Y"
READ F-O AT END MOVE "Y" TO WS-EOF
NOT AT END DISPLAY FO-REC WITH NO ADVANCING
END-READ
END-PERFORM
CLOSE F-O
DISPLAY " ".
