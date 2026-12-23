*>--- conformance-case
*> id: pb8067_function_pointer_in_subscript_and_argument_list
*> rules: [SR-8.4.3.2.3-2, SR-8.4.3.2.3-5, 2014-SR-8.4.2.2.2-2, 2014-SR-8.4.2.2.2-5]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> "if function-prototype-name-1 or function-pointer-name-1 is specified, the word FUNCTION may be omitted from
*> the function-identifier" (§2023:8.4.3.2.3 SR2, §2014:8.4.2.2.2 SR2) and "If function-pointer-name-1 is
*> specified, the parentheses shall be specified" (SR5 of both), so the parenthesis after FP is its argument
*> list wherever an identifier may be written: in a subscript, alone and in an expression, among several
*> subscripts, in a reference modifier, and in the argument list of another function. A function-pointer is a
*> data item no subscript may follow, so its parenthesis was given to the next subscript or argument
*> (COBOL2363, COBOL1543; kb/Work PB8067).
*> FP doubles its argument: FP(N) is 2 and FP(FP(N)) is 4.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8067D.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING A RETURNING R.
   COMPUTE R = A * 2 GOBACK.
END FUNCTION PB8067D.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8067P.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. FUNCTION PB8067D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FP USAGE FUNCTION-POINTER TO PB8067D.
01 N PIC 9(3) VALUE 1.
01 T. 02 E PIC X OCCURS 6.
01 T2. 02 F OCCURS 2. 03 G PIC X OCCURS 4.
01 X PIC X(6) VALUE "uvwxyz".
PROCEDURE DIVISION.
MP.
   SET FP TO ADDRESS OF FUNCTION PB8067D
   MOVE "abcdef" TO T MOVE "ABCDEFGH" TO T2
   DISPLAY "subscript " E(FP(N)) E(FP(N) + 1) E(FP(FP(N)))
   DISPLAY "subscripts " G(N FP(N)) G(FP(N) N) G(FP(N) FP(FP(N)))
   DISPLAY "modifier " X(FP(N):1) X(1:FP(N)) X(FP(N):FP(FP(N)))
   DISPLAY "argument " FUNCTION MAX(FP(N) 1) " " FUNCTION MAX(1 FP(N)) " " FUNCTION MAX(FP(N) FP(FP(N)))
   MOVE "*" TO E(FP(N)) DISPLAY "receiver " T
   STOP RUN.
END PROGRAM PB8067P.
