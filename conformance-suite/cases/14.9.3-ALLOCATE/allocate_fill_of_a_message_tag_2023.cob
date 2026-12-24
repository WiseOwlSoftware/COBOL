*>--- conformance-case
*> id: allocate_fill_of_a_message_tag_2023
*> rules: [GR-14.9.3.4-9]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> §2023:14.9.3.4 GR9: "If the INITIALIZED phrase is not specified and data-name-1 is specified, data items of class object or
*> class pointer in the allocated storage are initialized to null and the content of the other data items in the allocated storage
*> depends on the INITIALIZE clause of the OPTIONS paragraph. If it is specified, the content is that of the
*> specified-fill-character."
*> A message tag is of class message-tag, so it is one of the other data items. The null content is one value (§2023:8.4.3.10.4
*> GR4), so of two tags with two fill characters at least one is not NULL. With INITIALIZED the tag is NULL (GR7).
*> Fails if both tags without INITIALIZED are NULL, if a pointer or an object reference is not NULL, if the alphanumeric item does
*> not hold the fill character, or if the tag of the area with INITIALIZED is not NULL.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALLOCTAG23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FILLED PIC 9 VALUE 0.
01 WRONG PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    CALL "ALLOCTAGA23" USING FILLED WRONG
    CALL "ALLOCTAGB23" USING FILLED WRONG
    IF FILLED > 0 DISPLAY "TAG FILLED" ELSE DISPLAY "TAG NULL" END-IF
    DISPLAY "WRONG " WRONG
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
   05 T-IN USAGE MESSAGE-TAG.
   05 P-IN USAGE POINTER.
   05 O-IN USAGE OBJECT REFERENCE.
01 G TYPE TG BASED.
01 H TYPE TG BASED.
LINKAGE SECTION.
01 FILLED PIC 9.
01 WRONG PIC 9.
PROCEDURE DIVISION USING FILLED WRONG.
MAIN-P.
    ALLOCATE G
    IF X-IN OF G NOT = X"4141" ADD 1 TO WRONG END-IF
    IF P-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    IF O-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    IF T-IN OF G NOT = NULL ADD 1 TO FILLED END-IF
    ALLOCATE H INITIALIZED
    IF T-IN OF H NOT = NULL ADD 1 TO WRONG END-IF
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
   05 T-IN USAGE MESSAGE-TAG.
   05 P-IN USAGE POINTER.
   05 O-IN USAGE OBJECT REFERENCE.
01 G TYPE TG BASED.
01 H TYPE TG BASED.
LINKAGE SECTION.
01 FILLED PIC 9.
01 WRONG PIC 9.
PROCEDURE DIVISION USING FILLED WRONG.
MAIN-P.
    ALLOCATE G
    IF X-IN OF G NOT = X"4242" ADD 1 TO WRONG END-IF
    IF P-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    IF O-IN OF G NOT = NULL ADD 1 TO WRONG END-IF
    IF T-IN OF G NOT = NULL ADD 1 TO FILLED END-IF
    ALLOCATE H INITIALIZED
    IF T-IN OF H NOT = NULL ADD 1 TO WRONG END-IF
    GOBACK.
END PROGRAM ALLOCTAGB23.
