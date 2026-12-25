*>--- conformance-case
*> id: file_name_is_a_file_connector
*> rules: [GR-8.3.2.2.9-p1, 2014-GR-8.3.1.1.1.9-p1, 2002-GR-8.3.1.1.1.9-p1]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*>---
*> §2023:8.3.2.2.9: "A file-name identifies a file connector described in a file description entry or a sort-merge file description
*> entry within the file section of the data division."
*> F1 and F2 have file description entries and are assigned to one physical file; SF has a sort-merge entry. A connector has its
*> own open mode, position and record area, so the names tell the connectors apart: F1 is read twice and F2 once, and each has
*> its own record; after CLOSE F1, F2 is still open and goes on with its second record. SF gives back the records in the order of its own key.
*> Each OPEN statement has SHARING WITH READ ONLY, which allows the other one, for input (§2023:9.1.15). Without it "the implementor
*> defines the sharing mode in which the file is opened", and that may be exclusive access.
*> Fails if the name identifies the physical file, or one connector for both.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8FCN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "S23C8FC".
    SELECT F2 ASSIGN TO "S23C8FC" FILE STATUS IS S2.
    SELECT SF ASSIGN TO "S23C8FS".
DATA DIVISION.
FILE SECTION.
FD F1.
01 R1 PIC X(3).
FD F2.
01 R2 PIC X(3).
SD SF.
01 SR PIC X(3).
WORKING-STORAGE SECTION.
01 S2 PIC XX.
01 AT-END PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    WRITE R1 FROM "2ND"
    WRITE R1 FROM "3RD"
    WRITE R1 FROM "1ST"
    CLOSE F1
    OPEN INPUT SHARING WITH READ ONLY F1
    OPEN INPUT SHARING WITH READ ONLY F2
    READ F1
    READ F2
    READ F1
    DISPLAY "F1 " R1 " F2 " R2
    CLOSE F1
    READ F2
    DISPLAY "F2 " R2 " " S2
    CLOSE F2
    SORT SF ON ASCENDING KEY SR USING F1 OUTPUT PROCEDURE IS OUT-P
    STOP RUN.
OUT-P.
    PERFORM UNTIL AT-END = "Y"
        RETURN SF AT END MOVE "Y" TO AT-END NOT AT END DISPLAY "SF " SR END-RETURN
    END-PERFORM.
