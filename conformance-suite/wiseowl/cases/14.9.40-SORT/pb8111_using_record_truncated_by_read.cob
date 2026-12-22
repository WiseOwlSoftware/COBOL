*>--- conformance-case
*> id: pb8111_using_record_truncated_by_read
*> rules: [2002-GR-14.8.36.3-11, 2014-GR-14.9.36.3-12, GR-14.9.40.4-12, 2002-GR-14.8.29.3-13, 2014-GR-14.9.29.3-14, GR-14.9.30.4-14]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> docs/conformance D-SMA. "Each record is obtained as if a READ statement ... had been executed" (§2002:14.8.36.3 GR11 b),
*> §2014:14.9.36.3 GR12 b), §2023:14.9.40.4 GR12 b)), and a READ truncates a record longer than the maximum size of its file "on
*> the right to the maximum size" (§2002:14.8.29.3 GR13, §2014:14.9.29.3 GR14, §2023:14.9.30.4 GR14). So a record of 9 bytes, which a
*> sort file of 3 to 12 bytes allows, comes from a USING file of 3 to 6 bytes as the 6 bytes that a READ of it gives:
*> R the READ, T the SORT. N: with checking off, the record larger than the sort file's largest is sorted as the READ gave it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8111T.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT W1 ASSIGN TO "trunc8111.dat".
    SELECT I1 ASSIGN TO "trunc8111.dat" FILE STATUS FS.
    SELECT SL ASSIGN TO "trunc8111l.tmp".
    SELECT SV ASSIGN TO "trunc8111v.tmp".
DATA DIVISION.
FILE SECTION.
FD W1 RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON LW.
01 W1-REC PIC X(9).
FD I1 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS DEPENDING ON LI.
01 I1-REC PIC X(6).
SD SL RECORD IS VARYING IN SIZE FROM 3 TO 12 CHARACTERS DEPENDING ON LL.
01 SL-REC.
   05 SL-K PIC XX.
   05 SL-D PIC X(10).
SD SV RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS DEPENDING ON LV.
01 SV-REC.
   05 SV-K PIC XX.
   05 SV-D PIC X(4).
WORKING-STORAGE SECTION.
01 LW PIC 9.
01 LI PIC 9.
01 LL PIC 99.
01 LV PIC 9.
01 FS PIC XX.
01 E PIC 9.
PROCEDURE DIVISION.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT W1.
    MOVE 9 TO LW. MOVE "CCCCCCxyz" TO W1-REC. WRITE W1-REC.
    MOVE 4 TO LW. MOVE "AAAA" TO W1-REC. WRITE W1-REC.
    CLOSE W1.
    OPEN INPUT I1.
    READ I1 AT END CONTINUE END-READ.
    DISPLAY "R " FS " " LI " " I1-REC.
    CLOSE I1.
    MOVE 0 TO E.
    SORT SL ASCENDING KEY SL-K USING I1 OUTPUT PROCEDURE OL.
    MOVE 0 TO E.
    SORT SV ASCENDING KEY SV-K USING I1 OUTPUT PROCEDURE OV.
    DISPLAY "END".
    STOP RUN.
OL SECTION.
OL-P.
    PERFORM UNTIL E = 1
        RETURN SL AT END MOVE 1 TO E
            NOT AT END DISPLAY "T " LL " " SL-REC(1:LL) "."
        END-RETURN
    END-PERFORM.
OV SECTION.
OV-P.
    PERFORM UNTIL E = 1
        RETURN SV AT END MOVE 1 TO E
            NOT AT END DISPLAY "N " LV " " SV-REC(1:LV) "."
        END-RETURN
    END-PERFORM.
