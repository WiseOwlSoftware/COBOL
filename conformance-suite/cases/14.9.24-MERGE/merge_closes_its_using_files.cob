*>--- conformance-case
*> id: merge_closes_its_using_files
*> rules: [2002-GR-14.8.23.3-7, 2014-GR-14.9.23.3-7, GR-14.9.24.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.24.4 GR7 (§2014:14.9.23.3 GR7, §2002:14.8.23.3 GR7): all the records of the files of the USING
*> phrase are transferred; the processing of each file is initiated as if by an OPEN statement, and at the end
*> "The processing of the file is terminated. The termination is performed as if a CLOSE statement without
*> optional phrases had been executed."
*> After the MERGE statement each file can be opened, with the status 00, and its first record is read.
*> A compiler that leaves a file open gives the OPEN statement the status 41.
IDENTIFICATION DIVISION.
PROGRAM-ID. MCUF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    SUITE-COMPUTER PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT I1 ASSIGN TO "mcuf1.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS S1.
    SELECT I2 ASSIGN TO "mcuf2.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS S2.
    SELECT SW ASSIGN TO "mcuf.srt".
DATA DIVISION.
FILE SECTION.
FD I1.
01 R1 PIC X(2).
FD I2.
01 R2 PIC X(2).
SD SW.
01 RS PIC X(2).
WORKING-STORAGE SECTION.
01 S1 PIC XX.
01 S2 PIC XX.
01 DONE PIC X VALUE "N".
PROCEDURE DIVISION.
DECLARATIVES.
E-1 SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON I1 I2.
E-1-P.
    DISPLAY "USE PROCEDURE " S1 " " S2
    STOP RUN.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT I1 I2
    WRITE R1 FROM "A1"
    WRITE R1 FROM "C1"
    WRITE R2 FROM "B2"
    CLOSE I1 I2
    MERGE SW ON ASCENDING KEY RS USING I1 I2 OUTPUT PROCEDURE IS OUT-P
    OPEN INPUT I1 I2
    DISPLAY "OPEN " S1 " " S2
    READ I1 AT END DISPLAY "NO RECORD" END-READ
    READ I2 AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "READ " R1 " " R2
    CLOSE I1 I2
    STOP RUN.
OUT-P SECTION.
OUT-1.
    PERFORM UNTIL DONE = "Y"
        RETURN SW
            AT END MOVE "Y" TO DONE
            NOT AT END DISPLAY "RETURN " RS
        END-RETURN
    END-PERFORM.
