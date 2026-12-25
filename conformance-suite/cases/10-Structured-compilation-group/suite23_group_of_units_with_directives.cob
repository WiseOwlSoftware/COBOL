*>--- conformance-case
*> id: suite23_group_of_units_with_directives
*> rules: [GR-10.1-p1, 2002-GR-10-p1, 2014-GR-10.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:10.1: "A structured compilation group consists of zero, one, or more compilation units that have been processed
*> by text manipulation. A structured compilation group may contain compiler directives affecting compilation
*> processing or source listings, as specified in Clause 7, Compiler directing facility. Text manipulation compiler
*> directives may be logically represented in a structured compilation group but have no effect on compilation
*> processing."
*> The group has four compilation units: a function and three programs. Directives stand between the units and inside
*> them: LISTING and PAGE for the listing, TURN and FLAG-02 for the compilation, DEFINE and IF for the text manipulation.
*> The text manipulation has chosen one of two units with the name S23GRPB before the compilation, so that name is
*> not used twice, and it has put the literal of the DEFINE in no place where it was not asked for: the item PICK keeps its
*> own meaning in the program although PICK is a compilation variable too.
*> Fails if a directive between two units is refused or ends the group, if a unit after it is lost, or if both units
*> S23GRPB are compiled.
>>DEFINE PICK AS 2
>>LISTING ON
IDENTIFICATION DIVISION.
FUNCTION-ID. S23GRPF.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(8).
PROCEDURE DIVISION RETURNING R.
FUN-P.
    MOVE "FUNCTION" TO R
    GOBACK.
END FUNCTION S23GRPF.
>>PAGE THE NEXT PROGRAM
IDENTIFICATION DIVISION.
PROGRAM-ID. S23GRPA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION S23GRPF.
DATA DIVISION.
WORKING-STORAGE SECTION.
>>PAGE A NEW PAGE OF THE LISTING
01 PICK PIC X(4) VALUE "ITEM".
01 F-RES PIC X(8) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "UNIT A " PICK
    CALL "S23GRPB"
    CALL "S23GRPC"
    MOVE FUNCTION S23GRPF TO F-RES
    DISPLAY F-RES
    STOP RUN.
END PROGRAM S23GRPA.
>>IF PICK = 1
IDENTIFICATION DIVISION.
PROGRAM-ID. S23GRPB.
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "UNIT B, THE FIRST"
    GOBACK.
END PROGRAM S23GRPB.
>>ELSE
IDENTIFICATION DIVISION.
PROGRAM-ID. S23GRPB.
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "UNIT B, THE SECOND"
    GOBACK.
END PROGRAM S23GRPB.
>>END-IF
>>TURN EC-SIZE CHECKING OFF
IDENTIFICATION DIVISION.
PROGRAM-ID. S23GRPC.
PROCEDURE DIVISION.
SUB-P.
>>PAGE
    DISPLAY "UNIT C"
    GOBACK.
END PROGRAM S23GRPC.
