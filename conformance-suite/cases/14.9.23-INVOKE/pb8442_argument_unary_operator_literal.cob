*>--- conformance-case
*> id: pb8442_argument_unary_operator_literal
*> rules: [FMT-14.9.23.2, FMT-8.4.3.4.2, FMT-14.9.4.2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> An argument of INVOKE, of an inline method invocation and of CALL
*> with the NESTED phrase may be arithmetic-expression-1
*> (§2023:14.9.23.2, §2023:8.4.3.4.2, §2023:14.9.4.2), and "Any
*> arithmetic expression may be preceded by a unary operator"
*> (§2023:8.8.1.1; §2014:8.8.1 and §2002:8.8.1 in the same words). A
*> sign apart from the digits is no part of a literal: it "shall
*> appear as the leftmost character of the literal" (§2023:8.3.3.3.2
*> SR2), so - 20 is the unary operator and the literal 20.
*> DERIVATION. DBL doubles its argument: - 20 gives -40, - 20 + 1 is
*> -19 and gives -38, + 20 * 2 gives 80, - .5 gives -1, -20 + 1 (the
*> sign in the literal) gives -38. TWO has two arguments, - 20 + 1
*> and - 3 by content: -19 and -3.
*> WHY IT CAN FAIL. A reader that takes - 20 as a literal refuses its
*> separated sign, and counts - 20 + 1 as two arguments (kb/Work
*> PB8442).
CLASS-ID. P8442C INHERITS BASE.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. DBL.
DATA DIVISION. LINKAGE SECTION. 01 N PIC S9(3)V9. 01 R PIC S9(3).
PROCEDURE DIVISION USING BY VALUE N RETURNING R.
    COMPUTE R = N * 2.
END METHOD DBL.
METHOD-ID. SHW.
DATA DIVISION. LOCAL-STORAGE SECTION. 01 E PIC -(4)9.
LINKAGE SECTION. 01 N PIC S9(3).
PROCEDURE DIVISION USING N.
    MOVE N TO E. DISPLAY "INVOKE " E.
END METHOD SHW.
END OBJECT.
END CLASS P8442C.
PROGRAM-ID. P8442M.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS P8442C.
DATA DIVISION. WORKING-STORAGE SECTION.
01 O OBJECT REFERENCE P8442C.
01 ED PIC -(4)9.
PROCEDURE DIVISION.
    INVOKE P8442C "NEW" RETURNING O.
    MOVE O :: "DBL" (- 20) TO ED. DISPLAY "INLINE " ED.
    MOVE O :: "DBL" (- 20 + 1) TO ED. DISPLAY "INLINE " ED.
    MOVE O :: "DBL" (+ 20 * 2) TO ED. DISPLAY "INLINE " ED.
    MOVE O :: "DBL" (- .5) TO ED. DISPLAY "INLINE " ED.
    MOVE O :: "DBL" (-20 + 1) TO ED. DISPLAY "INLINE " ED.
    INVOKE O "SHW" USING - 20.
    INVOKE O "SHW" USING - 20 + 1.
    INVOKE O "SHW" USING BY CONTENT - 20 + 1.
    CALL "P8442N" AS NESTED USING - 20 + 1 BY CONTENT - 3.
    CALL "P8442N" AS NESTED USING BY CONTENT - 20 BY CONTENT + 3 - 1.
    STOP RUN.
PROGRAM-ID. P8442N.
DATA DIVISION. WORKING-STORAGE SECTION. 01 E1 PIC -(4)9. 01 E2 PIC -(4)9.
LINKAGE SECTION. 01 A PIC S9(3). 01 B PIC S9(3).
PROCEDURE DIVISION USING A B.
    MOVE A TO E1. MOVE B TO E2. DISPLAY "CALL " E1 " " E2.
    GOBACK.
END PROGRAM P8442N.
END PROGRAM P8442M.
