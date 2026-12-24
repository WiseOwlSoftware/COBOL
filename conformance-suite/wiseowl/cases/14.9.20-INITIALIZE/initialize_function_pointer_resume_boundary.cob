*>--- conformance-case
*> id: initialize_function_pointer_resume_boundary
*> rules: [GR-14.9.20.4-3, 2014-GR-14.9.19.3-3, GR-14.9.20.4-4,
*>    2014-GR-14.9.19.3-4, GR-14.9.39.4-14, 2014-GR-14.9.35.3-14]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> Fails if RESUME AT NEXT STATEMENT continues inside the implicit
*> INITIALIZE statement whose implicit SET raised the exception.
*> kb/Work PB9351. INITIALIZE G H N is three implicit INITIALIZE
*> statements (2023 14.9.20.4 GR3, 2014 14.9.19.3 GR3). Each of G and
*> H begins with three function-pointers, and the first implicit SET
*> into one (GR4) finds that FP addresses no function:
*> EC-FUNCTION-PTR-INVALID exists (2023 14.9.39.4 GR14, 2014
*> 14.9.35.3 GR14), the declarative runs, and "processing resumes at
*> the next implicit INITIALIZE statement, if any". So the
*> declarative runs once for G and once for H, the numeric item after
*> the pointers of each keeps 1, and N, the third operand, gets 5.
*> A resumption at the next elementary item runs it six times and
*> stores 5 in all three. The pointers of G and H still address
*> INIFPA: a SET that ends so changes no data item. The second
*> INITIALIZE has one operand, and the statement after it is the
*> next one.
*> WHY HERE AND NOT IN cases/: the program fills the storage of FP
*> through a based item, and the content of a pointer is the
*> implementor's.
>>TURN EC-FUNCTION-PTR-INVALID CHECKING ON
IDENTIFICATION DIVISION.
FUNCTION-ID. INIFPA.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC X.
01 R PIC X.
PROCEDURE DIVISION USING N RETURNING R.
MAIN-P.
    MOVE N TO R
    GOBACK.
END FUNCTION INIFPA.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIFP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION INIFPA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FT TYPEDEF USAGE FUNCTION-POINTER TO INIFPA.
01 GT TYPEDEF STRONG.
   05 GP TYPE FT OCCURS 3 TIMES.
   05 GN PIC 9.
01 FP TYPE FT.
01 FQ TYPE FT.
01 G TYPE GT.
01 H TYPE GT.
01 N PIC 9 VALUE 1.
01 PIC-8 PIC X(8) BASED.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-FUNCTION-PTR-INVALID.
D-P.
    DISPLAY "INVALID"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    SET FP TO ADDRESS OF FUNCTION INIFPA
    INITIALIZE G H REPLACING FUNCTION-POINTER DATA BY FP
        NUMERIC DATA BY 1
    DISPLAY "SET " GN OF G GN OF H N
    SET ADDRESS OF PIC-8 TO ADDRESS OF FP
    MOVE ALL "A" TO PIC-8
    INITIALIZE G H N REPLACING FUNCTION-POINTER DATA BY FP
        NUMERIC DATA BY 5
    DISPLAY "THREE " GN OF G GN OF H N
    INITIALIZE G REPLACING FUNCTION-POINTER DATA BY FP
        NUMERIC DATA BY 6
    DISPLAY "ONE " GN OF G
    SET FQ TO GP OF G (1)
    DISPLAY "KEPT " FUNCTION FQ ("G")
    SET FQ TO GP OF H (3)
    DISPLAY "KEPT " FUNCTION FQ ("H")
    STOP RUN.
END PROGRAM INIFP.
