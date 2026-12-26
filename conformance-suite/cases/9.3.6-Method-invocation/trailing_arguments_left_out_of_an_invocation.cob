*>--- conformance-case
*> id: trailing_arguments_left_out_of_an_invocation
*> rules: [GR-9.3.6-L3.1, 2014-GR-9.3.6-L3.1]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, match rule 1: "If the number of parameters in the invocation is less than the number of
*> parameters in the invoked method, and all parameters to the right of the parameter in the position that corresponds to
*> the number of parameters in the invocation are described with the OPTIONAL phrase, the invocation and the invoked
*> method shall be considered to have an equal number of parameters."
*> Q has three parameters, the second and the third OPTIONAL: one argument is enough, and both others are omitted. R has
*> three, the third alone OPTIONAL: one argument does not match, since the second is to its right too and is not OPTIONAL,
*> and the EC-OO-METHOD exception condition is set to exist (step 6). Two arguments match.
*> A compiler that looks at the last parameter alone runs R with one argument; one that lets only one argument be left
*> out does not run Q.
>>TURN EC-OO-METHOD CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TRLMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS TRLCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U USAGE OBJECT REFERENCE.
01 X PIC X VALUE "X".
01 Y PIC X VALUE "Y".
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
H-P.
    DISPLAY "NO METHOD"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    INVOKE TRLCLS "NEW" RETURNING U
    DISPLAY "Q WITH ONE"
    INVOKE U "Q" USING X
    DISPLAY "R WITH ONE"
    INVOKE U "R" USING X
    DISPLAY "R WITH TWO"
    INVOKE U "R" USING X Y
    STOP RUN.
END PROGRAM TRLMAIN.
IDENTIFICATION DIVISION.
CLASS-ID. TRLCLS INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. Q.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X.
01 B PIC X.
01 C PIC X.
PROCEDURE DIVISION USING A OPTIONAL B OPTIONAL C.
    DISPLAY "Q RUNS " A
    IF B IS OMITTED DISPLAY "SECOND OMITTED" END-IF
    IF C IS OMITTED DISPLAY "THIRD OMITTED" END-IF.
END METHOD Q.
METHOD-ID. R.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X.
01 B PIC X.
01 C PIC X.
PROCEDURE DIVISION USING A B OPTIONAL C.
    DISPLAY "R RUNS " A
    IF C IS OMITTED DISPLAY "THIRD OMITTED" END-IF.
END METHOD R.
END OBJECT.
END CLASS TRLCLS.
