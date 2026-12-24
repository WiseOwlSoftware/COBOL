*>--- conformance-case
*> id: pb8069_invalid_condition_function_reads_default
*> rules: [GR-13.18.31.4-3, 2014-GR-13.18.31.3-3, 2002-GR-13.16.29.3-3, GR-13.18.17.4-1,
*>     2014-GR-13.18.17.3-1, 2002-GR-13.16.16.3-1]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
*> "If condition-1 is true, the item's associated internal indicator is set to invalid on relation"
*> (§2023:13.18.31.4 GR3a, §2014:13.18.31.3 GR3a, §2002:13.16.29.3 GR3a), and where a default value is
*> established "any subsequent reference to that data item during the execution of the current VALIDATE
*> statement uses the default value rather than the actual content of the item" (§2023:13.18.17.4 GR1,
*> §2014:13.18.17.3 GR1, §2002:13.16.16.3 GR1), the argument of a function in condition-1 included. B(2) holds
*> spaces, invalid on format, so its default 7 is read: twice 7 is more than 10 and C is invalid. B(1) holds 03
*> and twice 3 is not. B is also an argument BY REFERENCE of a CALL.
*> The default's selection was placed ahead of the identification of the argument it reads, and the compiler
*> stopped with an internal error (kb/Work PB8069).
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8069TW.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 99.
01 R PIC 99.
PROCEDURE DIVISION USING A RETURNING R.
   COMPUTE R = A * 2 GOBACK.
END FUNCTION PB8069TW.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8069P.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. FUNCTION PB8069TW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9.
01 R.
   02 B PIC 99 OCCURS 2 DEFAULT 7.
   02 C PIC 9 INVALID WHEN FUNCTION PB8069TW (B (K)) > 10.
01 MC PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR C
            VALIDATE-STATUS "V" WHEN NO ERROR FOR C.
PROCEDURE DIVISION.
MP.
   MOVE "03  5" TO R
   MOVE 1 TO K VALIDATE R DISPLAY K " " MC
   MOVE 2 TO K VALIDATE R DISPLAY K " " MC
   CALL "PB8069N" USING B (1)
   STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8069N.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 99.
PROCEDURE DIVISION USING A.
   DISPLAY "called " A GOBACK.
END PROGRAM PB8069N.
END PROGRAM PB8069P.
