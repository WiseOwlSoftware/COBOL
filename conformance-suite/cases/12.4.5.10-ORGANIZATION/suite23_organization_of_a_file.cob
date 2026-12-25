*>--- conformance-case
*> id: suite23_organization_of_a_file
*> rules: [GR-12.4.5.10.3-1, FMT-12.4.5.10.2, 2014-GR-12.4.4.9.2-1,
*>    2002-GR-12.3.4.9.2-1, 2014-GR-9.1.6-p1, 2002-GR-9.1.6-p1, GR-9.1.6-p1, GR-9.1.7.2-p1,
*>    2002-FMT-12.3.4.1, 2002-GR-9.1.7.1-p1, 2014-GR-9.1.7.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.4.5.10.3 GR1: "The ORGANIZATION clause specifies the logical structure of a file. The file organization is
*> established at the time a physical file is created and cannot subsequently be changed."
*> Three files receive the records "3C" "1A" "2B" in this order, and each is read again by a second connector with
*> the same clause. The structure is that of the clause: the sequential file has the order of the WRITE statements
*> (§2023:9.1.7.2); the relative file, whose records were written with the numbers 3, 1 and 2, has the order of
*> the numbers and finds the record 2 by its number (§2023:9.1.7.3); the indexed file has the order of its key and finds
*> "2" by it (§2023:9.1.7.4).
*> The connector RX describes the sequential file as an indexed one. Its OPEN INPUT is unsuccessful with 39 where
*> the implementor validates the organization (§2023:14.9.27.4 GR10), and another refusal is allowed where the
*> implementor does not, so the program shows one line for every status, and the sequential connector then still reads the three records in their order: the organization is
*> the one of the creation.
*> Fails if a clause gives a file the structure of another one, or if the later description changes the file.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ORGN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SW ASSIGN TO "S23ORGNS.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT SR ASSIGN TO "S23ORGNS.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT RW ASSIGN TO "S23ORGNR.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM.
    SELECT RR ASSIGN TO "S23ORGNR.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC RELATIVE KEY IS NUM.
    SELECT IW ASSIGN TO "S23ORGNI.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM RECORD KEY IS IW-KEY.
    SELECT IR ASSIGN TO "S23ORGNI.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC RECORD KEY IS IR-KEY.
DATA DIVISION.
FILE SECTION.
FD SW.
01 SW-REC PIC X(2).
FD SR.
01 SR-REC PIC X(2).
FD RW.
01 RW-REC PIC X(2).
FD RR.
01 RR-REC PIC X(2).
FD IW.
01 IW-REC.
    05 IW-KEY PIC X.
    05 FILLER PIC X.
FD IR.
01 IR-REC.
    05 IR-KEY PIC X.
    05 FILLER PIC X.
WORKING-STORAGE SECTION.
01 NUM PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT SW RW IW
    MOVE "3C" TO SW-REC RW-REC IW-REC
    MOVE 3 TO NUM
    PERFORM WRITE-ALL
    MOVE "1A" TO SW-REC RW-REC IW-REC
    MOVE 1 TO NUM
    PERFORM WRITE-ALL
    MOVE "2B" TO SW-REC RW-REC IW-REC
    MOVE 2 TO NUM
    PERFORM WRITE-ALL
    CLOSE SW RW IW
    OPEN INPUT SR RR IR
    PERFORM 3 TIMES
        READ SR AT END MOVE "??" TO SR-REC END-READ
        READ RR NEXT RECORD AT END MOVE "??" TO RR-REC END-READ
        READ IR NEXT RECORD AT END MOVE "??" TO IR-REC END-READ
        DISPLAY SR-REC " " RR-REC " " IR-REC
    END-PERFORM
    MOVE 2 TO NUM
    READ RR INVALID KEY MOVE "??" TO RR-REC END-READ
    MOVE "2" TO IR-KEY
    READ IR INVALID KEY MOVE "??" TO IR-REC END-READ
    DISPLAY "BY 2: " RR-REC " " IR-REC
    CLOSE SR RR IR
    CALL "S23ORGX"
    STOP RUN.
WRITE-ALL.
    WRITE SW-REC
    WRITE RW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    WRITE IW-REC INVALID KEY DISPLAY "REFUSED" END-WRITE.
END PROGRAM S23ORGN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ORGX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RX ASSIGN TO "S23ORGNS.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL RECORD KEY IS X-KEY.
    SELECT SR ASSIGN TO "S23ORGNS.DAT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD RX.
01 X-REC.
    05 X-KEY PIC X.
    05 FILLER PIC X.
FD SR.
01 SR-REC PIC X(2).
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON RX.
USE-P.
    DISPLAY "THE OTHER ORGANIZATION: REFUSED, OR NO CHANGE"
    PERFORM SHOW-P
    STOP RUN.
SHOW-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON SR.
SHOW-X.
    DISPLAY "THE SEQUENTIAL FILE IS NOT READ"
    STOP RUN.
SHOW-P.
    OPEN INPUT SR
    PERFORM 3 TIMES
        READ SR AT END MOVE "??" TO SR-REC END-READ
        DISPLAY "STILL SEQUENTIAL " SR-REC
    END-PERFORM
    CLOSE SR.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN INPUT RX
    CLOSE RX
    DISPLAY "THE OTHER ORGANIZATION: REFUSED, OR NO CHANGE"
    PERFORM SHOW-P
    STOP RUN.
END PROGRAM S23ORGX.
