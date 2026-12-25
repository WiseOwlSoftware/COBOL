*>--- conformance-case
*> id: merge_opens_its_using_files_shared_read_only
*> rules: [GR-14.9.24.4-7, 2014-GR-14.9.23.3-7, 2002-GR-14.8.23.3-7, GR-14.9.27.4-4]
*> accept: {from: 2002}
*> requires: [A.3-34, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.24.4 GR7 a) (§2014:14.9.23.3 GR7, §2002:14.8.23.3 GR7): "If the file-control entry for the file has
*> a SHARING clause with the ALL phrase, the initiation is performed as if an OPEN statement with the INPUT
*> phrase and the SHARING WITH READ ONLY phrase had been executed". When a nonfatal exception condition exists as
*> a result of that OPEN, the MERGE statement ends "unless there is an applicable USE procedure that completes
*> normally, after which the MERGE statement continues processing as if the exception condition did not exist."
*> Another file connector has the file open in the extend mode and shares it with all others. An OPEN that shares
*> with readers only is refused with the I-O status 61, a nonfatal one.
*> U1 has no USE procedure: the MERGE ends before its output procedure, and the program goes on. U3 has one,
*> which completes normally for the 61: the MERGE goes on and reads U3, which is not open, with the I-O status 47
*> (§2023:9.1.13.7). The USE procedure ends the run there, for that status is a fatal one.
*> A compiler that opens the file as its SHARING clause says is not refused: it displays OUTPUT PROCEDURE. One
*> that ends the second MERGE after the USE procedure displays AFTER THE MERGE OF U3.
*> Whether U3 is read before the output procedure or at its first RETURN is left open: GR7 a) puts only the
*> initiation before it, and by GR9 the RETURN statements "are the requests for the next record". So the output
*> procedure of the second MERGE displays nothing before its RETURN; a compiler that gives it a record displays
*> A RECORD OF THE MERGE OF U3.
IDENTIFICATION DIVISION.
PROGRAM-ID. MOSRO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT U1 ASSIGN TO "mosro1.dat" SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS S1.
    SELECT U3 ASSIGN TO "mosro1.dat" SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS S3.
    SELECT OTHER-1 ASSIGN TO "mosro1.dat" SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL FILE STATUS IS SO.
    SELECT U2 ASSIGN TO "mosro2.dat".
    SELECT U4 ASSIGN TO "mosro4.dat".
    SELECT SW ASSIGN TO "mosro.srt".
DATA DIVISION.
FILE SECTION.
FD U1.
01 U1-R PIC 9(3).
FD U3.
01 U3-R PIC 9(3).
FD OTHER-1.
01 OTHER-R PIC 9(3).
FD U2.
01 U2-R PIC 9(3).
FD U4.
01 U4-R PIC 9(3).
SD SW.
01 SW-R PIC 9(3).
WORKING-STORAGE SECTION.
01 S1 PIC XX.
01 S3 PIC XX.
01 SO PIC XX.
01 E PIC 9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON U3.
D-P.
    DISPLAY "USE PROCEDURE OF U3 " S3
    IF S3 = "47"
        STOP RUN
    END-IF.
END DECLARATIVES.
MAIN SECTION.
M-P.
    OPEN OUTPUT OTHER-1 U2 U4
    MOVE 111 TO OTHER-R
    WRITE OTHER-R
    MOVE 222 TO U2-R
    WRITE U2-R
    MOVE 333 TO U4-R
    WRITE U4-R
    CLOSE OTHER-1 U2 U4
    OPEN EXTEND OTHER-1
    DISPLAY "OTHER CONNECTOR " SO
    MERGE SW ASCENDING KEY SW-R USING U1 U2 OUTPUT PROCEDURE O-S
    DISPLAY "AFTER THE MERGE OF U1 " S1
    MERGE SW ASCENDING KEY SW-R USING U3 U4 OUTPUT PROCEDURE O3-S
    DISPLAY "AFTER THE MERGE OF U3 " S3
    STOP RUN.
O-S SECTION.
O-P.
    DISPLAY "OUTPUT PROCEDURE"
    MOVE 0 TO E
    PERFORM UNTIL E = 1
        RETURN SW AT END MOVE 1 TO E
        END-RETURN
    END-PERFORM.
O3-S SECTION.
O3-P.
    RETURN SW AT END DISPLAY "AT END OF THE MERGE OF U3"
        NOT AT END DISPLAY "A RECORD OF THE MERGE OF U3"
    END-RETURN.
