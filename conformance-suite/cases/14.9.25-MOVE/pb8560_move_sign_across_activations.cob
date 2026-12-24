*>--- conformance-case
*> id: pb8560_move_sign_across_activations
*> rules: [GR-14.9.25.4-6, GR-13.18.42.4-2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8560 - the sign a MOVE represents is the sender's, and an activation boundary the item crosses keeps it.
*> §2023:14.9.25.4 GR6d.2.a: "the sign of the numeric value shall be represented in the receiving operand", the value that
*> enters "Alignment of the numeric value by decimal point, any necessary zero filling, any truncation of digits" (GR6d). So
*> MOVE -100 TO S99 leaves a negative zero, here seen as characters: SIGN IS LEADING SEPARATE holds '-' and 00.
*> DERIVATION: every line shows -00.
*>  FUNCTION   the function's returning item holds -00; the function-identifier is the sender of the MOVE (§2023:8.4.3.2.4
*>             GR1: the temporary has the returning item's description), so its sign is negative.
*>  ARGUMENT   a function's formal parameter is the caller's item (BY REFERENCE), so MOVE FF TO RR sends its -00.
*>  RETURNING, INLINE   a method's returning item, received by INVOKE and by an inline invocation's MOVE.
*>  BY REF     the method's MOVE is into the caller's item.
*>  PROPERTY   MOVE S3 TO PR OF O is a MOVE into a temporary of PR's description and the SET method, whose implicit definition
*>             is "MOVE LS-data-name TO data-name" (§2023:13.18.42.4 GR2); the GET method moves it back.
IDENTIFICATION DIVISION.
CLASS-ID. PB8560K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PR PIC S99 SIGN LEADING SEPARATE PROPERTY.
01 S3 PIC S999 VALUE -100.
PROCEDURE DIVISION.
METHOD-ID. MT.
DATA DIVISION.
LINKAGE SECTION.
01 RR PIC S99 SIGN LEADING SEPARATE.
PROCEDURE DIVISION RETURNING RR.
    MOVE S3 TO RR.
END METHOD MT.
METHOD-ID. MU.
DATA DIVISION.
LINKAGE SECTION.
01 RR PIC S99 SIGN LEADING SEPARATE.
PROCEDURE DIVISION USING RR.
    MOVE S3 TO RR.
END METHOD MU.
END OBJECT.
END CLASS PB8560K.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8560F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S3 PIC S999 VALUE -100.
LINKAGE SECTION.
01 RR PIC S99 SIGN LEADING SEPARATE.
PROCEDURE DIVISION RETURNING RR.
    MOVE S3 TO RR.
    GOBACK.
END FUNCTION PB8560F.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8560G.
DATA DIVISION.
LINKAGE SECTION.
01 FF PIC S99 SIGN LEADING SEPARATE.
01 RR PIC S99 SIGN LEADING SEPARATE.
PROCEDURE DIVISION USING FF RETURNING RR.
    MOVE FF TO RR.
    GOBACK.
END FUNCTION PB8560G.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8560A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB8560K
    PROPERTY PR
    FUNCTION PB8560F
    FUNCTION PB8560G.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O OBJECT REFERENCE PB8560K.
01 S3 PIC S999 VALUE -100.
01 G.
   05 L PIC S99 SIGN LEADING SEPARATE.
PROCEDURE DIVISION.
    MOVE PB8560F() TO L.
    DISPLAY "FUNCTION  [" G "]".
    MOVE S3 TO L.
    MOVE PB8560G(L) TO L.
    DISPLAY "ARGUMENT  [" G "]".
    INVOKE PB8560K "NEW" RETURNING O.
    MOVE 1 TO L.
    INVOKE O "MT" RETURNING L.
    DISPLAY "RETURNING [" G "]".
    MOVE 1 TO L.
    MOVE O :: "MT" TO L.
    DISPLAY "INLINE    [" G "]".
    MOVE 1 TO L.
    INVOKE O "MU" USING L.
    DISPLAY "BY REF    [" G "]".
    MOVE S3 TO PR OF O.
    MOVE 1 TO L.
    MOVE PR OF O TO L.
    DISPLAY "PROPERTY  [" G "]".
    STOP RUN.
END PROGRAM PB8560A.
