*>--- conformance-case
*> id: allocate_fill_beside_a_pointer_and_an_object_reference_2023
*> rules: [GR-14.9.3.4-9, FMT-14.9.3.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.3.4 GR9: "If the INITIALIZED phrase is not specified and data-name-1 is specified, data items of class object or
*> class pointer in the allocated storage are initialized to null and the content of the other data items in the allocated storage
*> depends on the INITIALIZE clause of the OPTIONS paragraph. If it is specified, the content is that of the
*> specified-fill-character."
*> Two programs with two fill characters allocate a record without INITIALIZED: the alphanumeric item holds the fill
*> character of its own program, and the pointer and the object reference are null. A compiler that fills the whole storage
*> has a pointer that is not NULL, and one that ignores the clause has another content in the alphanumeric item.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALLOCTAG23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WRONG PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    CALL "ALLOCTAGA23" USING WRONG
    CALL "ALLOCTAGB23" USING WRONG
    IF WRONG = 0 DISPLAY "FILL AND NULL" ELSE DISPLAY "OTHER CONTENT" END-IF
    STOP RUN.
END PROGRAM ALLOCTAG23.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALLOCTAGA23.
OPTIONS.
    INITIALIZE ALL TO X"41".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TG TYPEDEF STRONG.
   05 X-IN PIC X(2).
   05 P-IN USAGE POINTER.
   05 O-IN USAGE OBJECT REFERENCE.
01 G TYPE TG BASED.
LINKAGE SECTION.
01 WRONG PIC 9.
PROCEDURE DIVISION USING WRONG.
MAIN-P.
    ALLOCATE G
    IF X-IN OF G NOT = X"4141" ADD 1 TO WRONG END-IF
    IF P-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    IF O-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    GOBACK.
END PROGRAM ALLOCTAGA23.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALLOCTAGB23.
OPTIONS.
    INITIALIZE ALL TO X"42".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TG TYPEDEF STRONG.
   05 X-IN PIC X(2).
   05 P-IN USAGE POINTER.
   05 O-IN USAGE OBJECT REFERENCE.
01 G TYPE TG BASED.
LINKAGE SECTION.
01 WRONG PIC 9.
PROCEDURE DIVISION USING WRONG.
MAIN-P.
    ALLOCATE G
    IF X-IN OF G NOT = X"4242" ADD 1 TO WRONG END-IF
    IF P-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    IF O-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    GOBACK.
END PROGRAM ALLOCTAGB23.
