*>--- conformance-case
*> id: read_line_sequential_truncates_to_the_longest_record
*> rules: [GR-14.9.30.4-15, GR-12.4.5.10.3-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.30.4 GR15: "If the number of bytes in the record that is read is greater than the maximum size specified by
*> the record description entries for file-name-1, the record is truncated on the right to the maximum size", the I-O
*> status is '06', and "After the read the file position indicator will reference the next unread character in the
*> record."
*> The record description entries of F have two, six and three characters. The maximum, six, is neither the first nor the
*> last. The line has eight characters: the first READ gives six of them, the second READ the other two and the I-O
*> status '00'.
*> Fails if the size of the first or of the last record description entry is taken for the maximum.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDLSLNG3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT W ASSIGN TO "rdlslng3.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT F ASSIGN TO "rdlslng3.txt" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD W.
01 W-REC PIC X(8).
FD F.
01 F-A PIC X(2).
01 F-B PIC X(6).
01 F-C PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT W
    MOVE "ABCDEFGH" TO W-REC
    WRITE W-REC
    CLOSE W
    OPEN INPUT F
    READ F
    DISPLAY ST " [" F-B "]"
    READ F
    DISPLAY ST " [" F-A "]"
    CLOSE F
    STOP RUN.
