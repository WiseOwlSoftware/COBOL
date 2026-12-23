*>--- conformance-case
*> id: pb7999_call_parenthesized_factor_after_scalar
*> rules: [FMT-14.9.4.2, SR-8.4.2.3.3-2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> The CALL twin of pb7999_parenthesized_factor_after_scalar. BY CONTENT takes a list of arguments (§2023:14.9.4.2), each an identifier, a literal
*> or an arithmetic expression. A is no table element (§2023:8.4.2.3.3 SR2), so the "(" begins the second argument, (3 - 1) * 2 = 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7999CM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9 VALUE 6.
01 B PIC S9 VALUE 3.
PROCEDURE DIVISION.
    CALL "PB7999CS" AS NESTED USING BY CONTENT A (B - 1) * 2
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7999CS.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9.
01 Q PIC 9.
PROCEDURE DIVISION USING P Q.
    DISPLAY P " " Q
    GOBACK.
END PROGRAM PB7999CS.
END PROGRAM PB7999CM.
