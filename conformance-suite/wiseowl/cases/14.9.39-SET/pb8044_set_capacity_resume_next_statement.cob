*>--- conformance-case
*> id: pb8044_set_capacity_resume_next_statement
*> rules: [GR-14.9.39.4-30]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB8044; the EC-BOUND-SET determination of Annex A.4.4. A SET whose new capacity exceeds the expected capacity sets
      *> EC-BOUND-SET to exist (2023:14.9.39.4 GR30; 2014:14.9.35.3 GR30) and, unlike one past the implementor's maximum, does
      *> not leave the capacity unchanged. The condition is raised before the change, and the operation continues after RESUME
      *> AT NEXT STATEMENT (8.5.1.9.6; 2014:8.5.1.6.3.6), as it does for an implicit change.
>>TURN EC-BOUND-SET CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8044SC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   02 E PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 3 INITIALIZED VALUE 4.
01 L PIC 99.
01 N PIC 9 VALUE 5.
PROCEDURE DIVISION.
DECLARATIVES.
DS SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SET.
DP.
    MOVE C TO L
    DISPLAY "SET AT " L
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
    SET C TO N
    MOVE C TO L
    DISPLAY "1 " L " " E (5)
    SET C UP BY 2
    MOVE C TO L
    DISPLAY "2 " L
    SET C DOWN BY 1
    MOVE C TO L
    DISPLAY "3 " L
    SET C DOWN BY 3
    MOVE C TO L
    DISPLAY "4 " L
    STOP RUN.
