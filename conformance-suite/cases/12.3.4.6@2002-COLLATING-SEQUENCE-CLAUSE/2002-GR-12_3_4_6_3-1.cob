*>--- conformance-case
*> id: 2002-GR-12_3_4_6_3-1
*> rules: [2002-GR-12.3.4.6.3-1, 2002-GR-12.3.4.6.3-2, 2014-GR-12.4.4.6.3-1, GR-12.4.5.7.4-1,
*>    2014-GR-12.4.4.6.3-2, GR-12.4.5.7.4-2]
*> accept: {from: 2002}
*> requires: [A.3-41]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.3.4.6.3 GR1: "Each collating sequence is a fixed file attribute and the collating sequence is set upon the
*> successful execution of an OPEN statement that creates the physical file". §2002:12.3.4.6.3 GR2: "An alphanumeric
*> collating sequence referenced by alphabet-name-1 applies to any record keys of class alphanumeric, whether primary or
*> alternate, not specified in a key-level format of another COLLATING SEQUENCE clause in the file control entry." The
*> file-level alphabet places C before B before A. The records are written in another order and read back in the
*> sequence of the prime record key and then in the sequence of the alternate record key.
*> A compiler that orders a key by its native sequence displays ABC on the line of that key, so one that applies the
*> clause to the prime key alone shows ABC on the second line.
*> The later texts have the same rule: §2014:12.4.4.6.3 GR1, §2023:12.4.5.7.4 GR1, §2014:12.4.4.6.3 GR2,
*> §2023:12.4.5.7.4 GR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. COLLFIX.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET REV IS "C" "B" "A".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "COLLFIX.DAT"
        ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS K1
        ALTERNATE RECORD KEY IS K2 WITH DUPLICATES
        COLLATING SEQUENCE IS REV
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 REC.
   05 K1 PIC X.
   05 K2 PIC X.
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 L1 PIC X(3) VALUE SPACES.
01 L2 PIC X(3) VALUE SPACES.
01 I PIC 9.
PROCEDURE DIVISION.
    OPEN OUTPUT IXF
    MOVE "BA" TO REC
    WRITE REC
    MOVE "AC" TO REC
    WRITE REC
    MOVE "CB" TO REC
    WRITE REC
    CLOSE IXF
    OPEN INPUT IXF
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
        READ IXF NEXT RECORD AT END MOVE "?" TO K1 END-READ
        MOVE K1 TO L1 (I:1)
    END-PERFORM
    MOVE "C" TO K2
    START IXF KEY IS EQUAL TO K2 INVALID KEY DISPLAY "NO START" END-START
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
        READ IXF NEXT RECORD AT END MOVE "?" TO K2 END-READ
        MOVE K2 TO L2 (I:1)
    END-PERFORM
    CLOSE IXF
    DISPLAY "PRIME     " L1
    DISPLAY "ALTERNATE " L2
    STOP RUN.
