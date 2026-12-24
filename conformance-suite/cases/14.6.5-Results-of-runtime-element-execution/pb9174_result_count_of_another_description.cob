*>--- conformance-case
*> id: pb9174_result_count_of_another_description
*> rules: [GR-14.6.5-p1, GR-14.6.5-p2, 2014-GR-14.6.5-p1, 2014-GR-14.6.5-p2, 2002-GR-14.5.5-p1, 2002-GR-14.5.5-p2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> "The result of the execution of a program, function, or method that specifies a RETURNING phrase in its procedure division header, is the content of
*> the data item referenced by that RETURNING phrase" (§2023:14.6.5, §2014:14.6.5, §2002:14.5.5), so the length of the result is the length of the item
*> of the method that runs (§2023:13.18.38.4 GR8, §2014:13.18.38.3 GR8, §2002:13.16.36.3 GR8). The method may be reached through an interface or an
*> overridden method whose RETURNING item keeps data-name-1 elsewhere: the conformance rules name the clauses that shall be the same, and OCCURS is not
*> one of them (§2023:9.3.8.2.3, §2014:9.3.8.1.2, §2002:9.3.7.1.2). In GIVE the interface and the superclass count by the formal parameter, the methods
*> that run count by an item of the group, and both counts have the value of the argument, so every reading of the description gives one length.
*> A result cut to its first character, or used at the count another activation left (MORE returns five occurrences), fails a line.
IDENTIFICATION DIVISION.
INTERFACE-ID. PB9174I.
PROCEDURE DIVISION.
METHOD-ID. GIVE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 N PIC 9.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON A.
PROCEDURE DIVISION USING A RETURNING R.
END METHOD GIVE.
END INTERFACE PB9174I.
IDENTIFICATION DIVISION.
CLASS-ID. PB9174B INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE PB9174I.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. MAKE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 N PIC 9.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON A.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE A TO N
    MOVE "b" TO E(1).
END METHOD MAKE.
METHOD-ID. MORE.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 I PIC 9.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 Z PIC X.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON A.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE "Z" TO Z
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > A
        MOVE "K" TO E(I)
    END-PERFORM.
END METHOD MORE.
END FACTORY.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS PB9174I.
PROCEDURE DIVISION.
METHOD-ID. GIVE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 N PIC 9.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON N.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE "5abcde" TO R
    MOVE A TO N.
END METHOD GIVE.
END OBJECT.
END CLASS PB9174B.
IDENTIFICATION DIVISION.
CLASS-ID. PB9174D INHERITS PB9174B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB9174B.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. MAKE OVERRIDE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9.
01 R.
   02 N PIC 9.
   02 E PIC X OCCURS 1 TO 5 DEPENDING ON N.
PROCEDURE DIVISION USING A RETURNING R.
    MOVE "5ABCDE" TO R
    MOVE A TO N.
END METHOD MAKE.
END FACTORY.
END CLASS PB9174D.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9174.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB9174B
    CLASS PB9174D
    INTERFACE PB9174I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB9174B.
01 I USAGE OBJECT REFERENCE PB9174I.
01 F USAGE OBJECT REFERENCE FACTORY OF PB9174B.
01 T PIC X(20).
01 L PIC 99.
PROCEDURE DIVISION.
    INVOKE PB9174B "NEW" RETURNING O
    SET I TO O
    SET F TO PB9174D
*> the first activation of the run unit: no other has left a count
    DISPLAY "[" I :: "GIVE" (3) "][" F :: "MAKE" (2) "]"
*> after an activation with five occurrences
    DISPLAY "[" PB9174B :: "MORE" (5) "][" I :: "GIVE" (2) "]"
    DISPLAY "[" PB9174B :: "MORE" (5) "][" F :: "MAKE" (3) "]"
*> the interface and the class give one result
    IF I :: "GIVE" (4) = O :: "GIVE" (4) DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL" END-IF
    MOVE SPACES TO T
    STRING I :: "GIVE" (1) F :: "MAKE" (4) PB9174B :: "MORE" (2) "!" DELIMITED BY SIZE INTO T
    DISPLAY "[" T "]"
    MOVE FUNCTION LENGTH(I :: "GIVE" (4)) TO L
    DISPLAY L
    MOVE FUNCTION LENGTH(F :: "MAKE" (1)) TO L
    DISPLAY L
    STOP RUN.
END PROGRAM PB9174.
