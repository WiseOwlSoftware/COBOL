*>--- conformance-case
*> id: suite23_assign_using_data_item
*> rules: [SR-12.4.5.2-7, GR-12.4.5.3-3, FMT-12.4.5.1, 2014-SR-12.4.4.2-7, 2002-SR-12.3.4.2-7,
*>    2014-GR-12.4.4.3-3, 2002-GR-12.3.4.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.4.5.2 SR7: "Data-name-1 shall reference an alphanumeric data item and shall not be subordinate to the
*> file description entry for file-name-1" (§2014:12.4.4.2 SR7, §2002:12.3.4.2 SR7 the same). §2023:12.4.5.3 GR3: "The association occurs at the time of execution of
*> an OPEN, SORT, or MERGE statement that referenced file-name-1", and with the USING phrase the connector is
*> associated with "a physical file identified by the content of the data item referenced by data-name-1" (GR3 b).
*> The data item of DYN is an elementary one of working storage, that of DYN2 one of another file's record, subordinate
*> to that file's description entry and not to its own file's, which SR7 allows. Two OPEN statements of DYN find
*> two contents, and DYN writes one record to each file. DYN2, opened with the first content and then with the
*> second, reads them. What a content means is the implementor's (GR4), so no literal of an ASSIGN clause is
*> expected to name one of these files.
*> Fails if the content at the time of the OPEN does not decide the file: a change of the content after the OPEN
*> of DYN, or before the second OPEN of DYN2, would lead to the other record or to none.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23USNG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT DYN ASSIGN USING FILE-ID ORGANIZATION IS SEQUENTIAL.
    SELECT DYN2 ASSIGN USING N-NAME ORGANIZATION IS SEQUENTIAL.
    SELECT NAMES ASSIGN TO "S23USGN.DAT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD DYN.
01 DYN-REC PIC X(3).
FD DYN2.
01 DYN2-REC PIC X(3).
FD NAMES.
01 N-REC.
    05 N-NAME PIC X(12).
WORKING-STORAGE SECTION.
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
    OPEN OUTPUT NAMES
    MOVE "S23USGA.DAT" TO N-NAME
    PERFORM SHOW-P
    MOVE "S23USGB.DAT" TO N-NAME
    PERFORM SHOW-P
    CLOSE NAMES
    STOP RUN.
SHOW-P.
    OPEN INPUT DYN2
    READ DYN2 AT END MOVE "END" TO DYN2-REC END-READ
    DISPLAY "READ " DYN2-REC
    CLOSE DYN2.
