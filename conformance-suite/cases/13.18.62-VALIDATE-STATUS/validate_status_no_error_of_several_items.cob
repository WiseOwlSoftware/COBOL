*>--- conformance-case
*> id: validate_status_no_error_of_several_items
*> rules: [GR-13.18.62.4-3, 2014-GR-13.18.62.3-3, 2002-GR-13.16.60.3-3,
*>    GR-13.18.62.4-2, 2014-GR-13.18.62.3-2, 2002-GR-13.16.60.3-2,
*>    2014-FMT-13.18.62.1, 2002-FMT-13.16.60.1, FMT-13.18.62.2]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:13.18.62.4 GR3 (§2014:13.18.62.3 GR3, §2002:13.16.60.3 GR3): the NO ERROR phrase takes effect "when the associated internal
*> indicator of the data item referenced by identifier-2 is still set to its initial valid value", and GR2 says the same of
*> ERROR and an indicator that is not. Each rule speaks of one item, the data item referenced by identifier-2, and the FOR
*> phrase may name several, so each phrase takes effect when it does for one of them. A is invalid on content and B is valid:
*>   S1  NO ERROR FOR A B       takes effect for B     OK!
*>   S2  ERROR FOR A B          takes effect for A     BAD
*>   S3  NO ERROR FOR A         does not               spaces (GR6)
*> Then both are valid: OK!, spaces, OK!. Then both are invalid: spaces, BAD, spaces.
IDENTIFICATION DIVISION.
PROGRAM-ID. VSNOERR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 A PIC X.
      88 VALUE "X" IS INVALID.
   05 B PIC X.
      88 VALUE "X" IS INVALID.
01 MSGS.
   05 S1 PIC X(3) VALIDATE-STATUS "OK!" WHEN NO ERROR ON CONTENT FOR A B.
   05 S2 PIC X(3) VALIDATE-STATUS "BAD" WHEN ERROR ON CONTENT FOR A B.
   05 S3 PIC X(3) VALIDATE-STATUS "OK!" WHEN NO ERROR ON CONTENT FOR A.
PROCEDURE DIVISION.
MAIN.
    MOVE "XQ" TO REC
    PERFORM CHECK-IT
    MOVE "QQ" TO REC
    PERFORM CHECK-IT
    MOVE "XX" TO REC
    PERFORM CHECK-IT
    STOP RUN.
CHECK-IT.
    MOVE ALL "*" TO MSGS
    VALIDATE REC
    DISPLAY "[" S1 "][" S2 "][" S3 "]".
