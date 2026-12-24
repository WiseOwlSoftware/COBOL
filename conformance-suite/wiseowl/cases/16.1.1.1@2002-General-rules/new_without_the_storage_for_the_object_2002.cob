*>--- conformance-case
*> id: new_without_the_storage_for_the_object_2002
*> rules: [2002-GR-16.1.1.1-2]
*> accept: [2002]
*> files: [toobig_class_lib.cbl]
*> build: ["toobig_class_lib.cbl > TOOBIGLB", "{self}"]
*> source-format: free
*>---
*> §2002:16.1.1.1 GR2: "If resources needed to create a new object are
*> not available, the returned object reference is set to NULL, and the
*> EC-OO-RESOURCE exception condition is set to exist and is propagated
*> back to the runtime element that invoked the New method."
*> Which resources there are is the implementation's. The object of TOOBIG
*> holds a table of 1,073,741,823 occurrences of 4096 characters each: four
*> terabytes, which the managed heap refuses at once. Only a table of
*> dynamic capacity is as large, and 2002 has none, so the class is
*> compiled at 2014 (wiseowl/options holds its edition) and this program,
*> which invokes New, at 2002. new_without_the_storage_for_the_object is
*> the same program at 2014 and 2023.
*> With checking on the condition reaches the declarative of the program;
*> with checking off no condition is raised. The reference is NULL in both.
*> Fails if New ends the run unit, gives a reference, or sets no condition.
>>TURN EC-OO-RESOURCE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NEWRES.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS TOOBIG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE TOOBIG.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO-RESOURCE.
H-P.
    DISPLAY "CONDITION SET"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    INVOKE TOOBIG "New" RETURNING O
    IF O = NULL DISPLAY "TOOBIG NULL" ELSE DISPLAY "TOOBIG CREATED" END-IF
>>TURN EC-OO-RESOURCE CHECKING OFF
    INVOKE TOOBIG "New" RETURNING O
    IF O = NULL DISPLAY "TOOBIG NULL" ELSE DISPLAY "TOOBIG CREATED" END-IF
    STOP RUN.
END PROGRAM NEWRES.
