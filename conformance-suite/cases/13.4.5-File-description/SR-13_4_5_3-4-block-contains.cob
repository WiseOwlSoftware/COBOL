*>--- conformance-case
*> id: SR-13_4_5_3-4-block-contains
*> rules: [SR-13.4.5.3-4]
*> source-format: free
*>---
*> §2023:13.4.5.3 SR4: for a line sequential file "neither the BLOCK CONTAINS clause nor the RECORD CONTAINS clause shall be specified." The
*> BLOCK CONTAINS clause. Refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC18.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT A ASSIGN TO "lsblk.txt" LINE SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD A BLOCK CONTAINS 10 RECORDS.
01 AR PIC X.
PROCEDURE DIVISION.
    STOP RUN.
