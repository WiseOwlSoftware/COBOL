*>--- conformance-case
*> id: return_into_strongly_typed_group
*> rules: [SR-14.9.34.3-3, 2014-SR-14.9.32.2-3, 2002-SR-14.8.32.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.34.3 SR3: "If identifier-1 is a strongly-typed group item, there shall be exactly one record area subordinate to the SD
*> for file-name-1. This record area shall be a strongly-typed group item of the same type as identifier-1."
*> SF has one record area, of the type of W. The two records are released in the order 2, 1 and returned in the order 1, 2.
*> Fails if the compiler refuses the statement, or if W has another content than the record.
IDENTIFICATION DIVISION.
PROGRAM-ID. RETSTR23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "retstr.tmp".
DATA DIVISION.
FILE SECTION.
SD SF.
01 S-REC TYPE T1.
WORKING-STORAGE SECTION.
01 T1 TYPEDEF STRONG.
   05 T-K PIC 9.
   05 T-V PIC X(3).
01 W TYPE T1.
PROCEDURE DIVISION.
MAIN-P.
    SORT SF ON ASCENDING KEY T-K OF S-REC INPUT PROCEDURE IS IN-P OUTPUT PROCEDURE IS OUT-P
    STOP RUN.
IN-P.
    MOVE 2 TO T-K OF S-REC MOVE "two" TO T-V OF S-REC RELEASE S-REC
    MOVE 1 TO T-K OF S-REC MOVE "one" TO T-V OF S-REC RELEASE S-REC.
OUT-P.
    PERFORM 2 TIMES
        RETURN SF INTO W AT END DISPLAY "NONE" NOT AT END DISPLAY T-V OF W END-RETURN
    END-PERFORM.
