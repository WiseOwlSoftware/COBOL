*>--- conformance-case
*> id: reference_arguments_of_classes_2023
*> rules: [GR-14.8.1-p1, SR-14.8.2.3.2-p1, SR-14.8.2.3.2-p2,
*>    SR-14.8.2.3.2-p3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> The accepted forms of §2023:14.8.2.3.2 (arguments passed by reference to elementary formal parameters) in CALL ... AS
*> NESTED, whose syntax rules refer to the conformance rules: "The conformance rules for parameters and returning items apply
*> at compile time when an explicit reference is made to them from a syntax rule." (§2023:14.8.1)
*>   U a universal object reference to a universal one, K one described with the class RAC23K to one of the same class: "If
*>     either the formal parameter or the corresponding argument is an object reference, the corresponding argument or formal
*>     parameter shall be an object reference".
*>   D a data pointer to a data pointer, P a program-pointer to a program-pointer: "the corresponding formal parameter or
*>     argument shall be of class pointer and the corresponding items shall be of the same category." R a pointer restricted
*>     to the type T1: "both shall be restricted and of the same type."
*>   Each callee shows what it receives and changes it, and the caller sees the change, since the item is passed by
*>   reference.
*>   F is a CALL with neither NESTED nor a program-prototype-name, whose argument does not fit the formal parameter; no
*>   syntax rule of it refers to these rules, so the program translates. It is not executed.
*> Fails if the compiler refuses one of the pairs or the CALL of F, or if an item does not reach the callee or come back.
CLASS-ID. RAC23K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. SPEAK.
PROCEDURE DIVISION.
    DISPLAY "OBJECT OF RAC23K".
END METHOD SPEAK.
END OBJECT.
END CLASS RAC23K.
IDENTIFICATION DIVISION.
PROGRAM-ID. RAC23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS RAC23K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T1 TYPEDEF STRONG IS GLOBAL.
   05 T1-X PIC X(3).
01 T1P TYPEDEF IS GLOBAL USAGE POINTER TO T1.
01 G1 TYPE T1.
01 A-U USAGE OBJECT REFERENCE.
01 A-K USAGE OBJECT REFERENCE RAC23K.
01 A-D USAGE POINTER.
01 A-P USAGE PROGRAM-POINTER.
01 A-R TYPE T1P.
01 X PIC X(3) VALUE "abc".
01 RUN-F PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE RAC23K "NEW" RETURNING A-K
    SET A-U TO A-K
    CALL "RAC23U" AS NESTED USING BY REFERENCE A-U
    IF A-U = NULL DISPLAY "U CHANGED" ELSE DISPLAY "U KEPT" END-IF
    CALL "RAC23C" AS NESTED USING BY REFERENCE A-K
    IF A-K = NULL DISPLAY "K CHANGED" ELSE DISPLAY "K KEPT" END-IF
    SET A-D TO ADDRESS OF X
    CALL "RAC23D" AS NESTED USING BY REFERENCE A-D
    IF A-D = NULL DISPLAY "D CHANGED" ELSE DISPLAY "D KEPT" END-IF
    SET A-P TO ADDRESS OF PROGRAM "RAC23F"
    CALL "RAC23P" AS NESTED USING BY REFERENCE A-P
    IF A-P = NULL DISPLAY "P CHANGED" ELSE DISPLAY "P KEPT" END-IF
    MOVE "xyz" TO T1-X OF G1
    SET A-R TO ADDRESS OF G1
    CALL "RAC23R" AS NESTED USING BY REFERENCE A-R
    IF A-R = NULL DISPLAY "R CHANGED" ELSE DISPLAY "R KEPT" END-IF
    IF RUN-F = 1
        CALL "RAC23F" USING BY REFERENCE X
    END-IF
    DISPLAY "F TRANSLATED"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. RAC23U.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE.
PROCEDURE DIVISION USING L.
    INVOKE L "SPEAK"
    SET L TO NULL
    GOBACK.
END PROGRAM RAC23U.
IDENTIFICATION DIVISION.
PROGRAM-ID. RAC23C.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE RAC23K.
PROCEDURE DIVISION USING L.
    INVOKE L "SPEAK"
    SET L TO NULL
    GOBACK.
END PROGRAM RAC23C.
IDENTIFICATION DIVISION.
PROGRAM-ID. RAC23D.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE POINTER.
01 LX PIC X(3) BASED.
PROCEDURE DIVISION USING L.
    SET ADDRESS OF LX TO L
    DISPLAY "POINTER TO " LX
    SET L TO NULL
    GOBACK.
END PROGRAM RAC23D.
IDENTIFICATION DIVISION.
PROGRAM-ID. RAC23P.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE PROGRAM-POINTER.
PROCEDURE DIVISION USING L.
    IF L = NULL DISPLAY "NO PROGRAM" ELSE DISPLAY "PROGRAM POINTER" END-IF
    SET L TO NULL
    GOBACK.
END PROGRAM RAC23P.
IDENTIFICATION DIVISION.
PROGRAM-ID. RAC23R.
DATA DIVISION.
LINKAGE SECTION.
01 L TYPE T1P.
01 LT TYPE T1 BASED.
PROCEDURE DIVISION USING L.
    SET ADDRESS OF LT TO L
    DISPLAY "RESTRICTED POINTER TO " T1-X OF LT
    SET L TO NULL
    GOBACK.
END PROGRAM RAC23R.
END PROGRAM RAC23.
IDENTIFICATION DIVISION.
PROGRAM-ID. RAC23F.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(9).
PROCEDURE DIVISION USING L.
    DISPLAY "NOT CALLED"
    GOBACK.
END PROGRAM RAC23F.
