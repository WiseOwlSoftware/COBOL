*>--- conformance-case
*> id: suite23_assign_using_data_item
*> rules: [SR-12.4.5.2-7, GR-12.4.5.3-4]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.2 SR7: "Data-name-1 shall reference an alphanumeric data item and shall not be subordinate to the
*> file description entry for file-name-1." §2023:12.4.5.3 GR4: "When the USING phrase is specified, the meaning
*> and rules for the allowable content of the data item referenced by data-name-1 are defined by the implementor."
*> The data item is an elementary one of working storage, then one of another file's record, subordinate to that
*> file's description entry and not to its own file's, which SR7 allows. The content is a plain name of letters,
*> digits and a period, the form of the literals of the suite's ASSIGN clauses, and it identifies the physical file at
*> the time of the OPEN (GR3 b)): DYN writes one record to S23USGA.DAT and one to S23USGB.DAT, and the connectors
*> with these names as literals read them. The rest of the meaning of a content is the implementor's.
*> Fails if the content at the time of the OPEN does not name the file: the first file then holds B, or no file is
*> found.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23USNG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT DYN ASSIGN USING FILE-ID ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT DYN2 ASSIGN USING N-NAME ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT NAMES ASSIGN TO "S23USGN.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FA ASSIGN TO "S23USGA.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FB ASSIGN TO "S23USGB.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD DYN.
01 DYN-REC PIC X(3).
FD DYN2.
01 DYN2-REC PIC X(3).
FD NAMES.
01 N-REC.
    05 N-NAME PIC X(12).
FD FA.
01 A-REC PIC X(3).
FD FB.
01 B-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 FILE-ID PIC X(12) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "S23USGA.DAT" TO FILE-ID
    OPEN OUTPUT DYN
    MOVE "S23USGB.DAT" TO FILE-ID
    MOVE "AAA" TO DYN-REC
    WRITE DYN-REC
    CLOSE DYN
    OPEN OUTPUT DYN
    MOVE "BBB" TO DYN-REC
    WRITE DYN-REC
    CLOSE DYN
    OPEN INPUT FA FB
    READ FA AT END MOVE "END" TO A-REC END-READ
    READ FB AT END MOVE "END" TO B-REC END-READ
    DISPLAY "A " A-REC " B " B-REC
    CLOSE FA FB
    OPEN OUTPUT NAMES
    MOVE "S23USGB.DAT" TO N-NAME
    OPEN INPUT DYN2
    READ DYN2 AT END MOVE "END" TO DYN2-REC END-READ
    DISPLAY "BY A RECORD OF ANOTHER FILE " DYN2-REC " " ST
    CLOSE DYN2 NAMES
    STOP RUN.
