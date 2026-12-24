*>--- conformance-case
*> id: 2002-SR-14_8_37_2-2-2
*> rules: [2002-SR-14.8.37.2-2, 2014-SR-14.9.37.2-2, SR-14.9.41.3-2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.37.2 SR2: "If the organization of the file referenced by file-name-1 is sequential, either the FIRST or
*> the LAST phrase shall be specified." A refusal: the START statement for a sequential file has neither the FIRST nor
*> the LAST phrase. A compiler that accepts it has no record to position the file at.
*> The later texts have the same rule: §2014:14.9.37.2 SR2, §2023:14.9.41.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. STSEQNO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SFILE ASSIGN TO "STSEQNO"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  SFILE.
01  SREC PIC X(4).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT SFILE
    MOVE "AAAA" TO SREC
    WRITE SREC
    CLOSE SFILE
    OPEN INPUT SFILE
    START SFILE
        INVALID KEY CONTINUE
    END-START
    CLOSE SFILE
    DISPLAY "ACCEPTED"
    STOP RUN.
