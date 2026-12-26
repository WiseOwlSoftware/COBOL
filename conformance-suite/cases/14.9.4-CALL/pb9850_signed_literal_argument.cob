*>--- conformance-case
*> id: pb9850_signed_literal_argument
*> rules: [FMT-14.9.4.2, FMT-14.9.23.2, SR-8.3.3.3.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The arguments of CALL ... AS NESTED (§2023:14.9.4.2 Format 2) and of
*> INVOKE (§2023:14.9.23.2) follow one another with no more than a
*> separator between them, and one may be a numeric literal. "If a sign
*> is used, it shall appear as the leftmost character of the literal"
*> (§2023:8.3.3.3.2 SR2), and an arithmetic operator is preceded by a
*> space and followed by a space (§2023:8.7.1): A -2.5 is two
*> arguments, A - 2.5 is one.
*> DERIVATION. A is 7. TWO shows its two arguments: 7 and -2.5 after an
*> identifier, after a comma, after a literal and by content; 7 and
*> +2.5. ONE shows 7 - 2.5 = 4.5. THREE has -1, -2, 7. The method shows
*> 7 and -2.5. The statement after the CALL has its own operands: A - 3
*> is 4, and ADD -1 A gives 6.
*> WHY IT CAN FAIL. A reader that takes the sign after an argument as an
*> operator refuses the statement or passes one argument (kb/Work
*> PB9850).
CLASS-ID. P9850C INHERITS BASE.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. SHW.
DATA DIVISION. LOCAL-STORAGE SECTION. 01 E PIC -9.9. 01 F PIC -9.9.
LINKAGE SECTION. 01 M PIC S9V9. 01 N PIC S9V9.
PROCEDURE DIVISION USING M N.
    MOVE M TO E. MOVE N TO F. DISPLAY "INVOKE " E " " F.
END METHOD SHW.
END OBJECT.
END CLASS P9850C.
PROGRAM-ID. P9850M.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS P9850C.
DATA DIVISION. WORKING-STORAGE SECTION.
01 A PIC S9V9 VALUE 7.
01 B PIC S9V9 VALUE 0.
01 E PIC -9.9.
01 O USAGE OBJECT REFERENCE P9850C.
PROCEDURE DIVISION.
    CALL "TWO" AS NESTED USING A -2.5
    CALL "TWO" AS NESTED USING A, -2.5
    CALL "TWO" AS NESTED USING 7 -2.5
    CALL "TWO" AS NESTED USING BY CONTENT A -2.5
    CALL "TWO" AS NESTED USING A +2.5
    CALL "ONE" AS NESTED USING A - 2.5
    CALL "THREE" AS NESTED USING -1 -2 A
    COMPUTE B = A - 3
    MOVE B TO E. DISPLAY "B " E.
    INVOKE P9850C "NEW" RETURNING O.
    INVOKE O "SHW" USING A -2.5.
    INVOKE O "SHW" USING BY CONTENT A, -2.5
    ADD -1 A GIVING B
    MOVE B TO E. DISPLAY "B " E.
    STOP RUN.
PROGRAM-ID. TWO.
DATA DIVISION. WORKING-STORAGE SECTION. 01 E PIC -9.9. 01 F PIC -9.9.
LINKAGE SECTION. 01 M PIC S9V9. 01 N PIC S9V9.
PROCEDURE DIVISION USING M N.
    MOVE M TO E. MOVE N TO F. DISPLAY "TWO " E " " F.
    GOBACK.
END PROGRAM TWO.
PROGRAM-ID. ONE.
DATA DIVISION. WORKING-STORAGE SECTION. 01 E PIC -9.9.
LINKAGE SECTION. 01 M PIC S9V9.
PROCEDURE DIVISION USING M.
    MOVE M TO E. DISPLAY "ONE " E.
    GOBACK.
END PROGRAM ONE.
PROGRAM-ID. THREE.
DATA DIVISION. WORKING-STORAGE SECTION.
01 E PIC -9.9. 01 F PIC -9.9. 01 G PIC -9.9.
LINKAGE SECTION. 01 M PIC S9V9. 01 N PIC S9V9. 01 P PIC S9V9.
PROCEDURE DIVISION USING M N P.
    MOVE M TO E. MOVE N TO F. MOVE P TO G.
    DISPLAY "THREE " E " " F " " G.
    GOBACK.
END PROGRAM THREE.
END PROGRAM P9850M.
