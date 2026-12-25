*>--- conformance-case
*> id: universal_argument_variable_length_group_no_match
*> rules: [GR-9.3.5.3-7, 2014-GR-9.3.5.2-7]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.5, A.4.12]
*> source-format: free
*>---
*> §2023:9.3.5.3 item 7 (§2014:9.3.5.2 item 7): "If the parameter is a variable-length group, sufficient information
*> to determine if this group would match the group is specified in the invoke statement." Two variable-length groups
*> are compatible when their variable-length data items correspond (§2023:8.5.1.12, §2014:8.5.1.9).
*> G1 has its dynamic-length item where the formal parameter of M has it, after two characters: M runs. G2 has it
*> after three, so its items do not correspond to those of the parameter and M does not run. Which of the two
*> exception conditions of the invocation shows that, EC-OO-METHOD or EC-OO-UNIVERSAL, is not looked at. A compiler
*> that takes any variable-length group for any other one runs M a second time.
>>TURN EC-OO CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. VLGUNIK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 H PIC X(2).
   05 D PIC X DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION USING G.
    DISPLAY "M RUNS " H " " D.
END METHOD M.
END OBJECT.
END CLASS VLGUNIK.
IDENTIFICATION DIVISION.
PROGRAM-ID. VLGUNI.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS VLGUNIK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U USAGE OBJECT REFERENCE.
01 G1.
   05 H1 PIC X(2) VALUE "h1".
   05 D1 PIC X DYNAMIC LENGTH LIMIT IS 8.
01 G2.
   05 H2 PIC X(3) VALUE "h22".
   05 D2 PIC X DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION.
DECLARATIVES.
DECL SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO.
DECL-P.
    DISPLAY "NO MATCH".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    INVOKE VLGUNIK "NEW" RETURNING U
    MOVE "first" TO D1
    MOVE "other" TO D2
    INVOKE U "M" USING G1
    INVOKE U "M" USING G2
    DISPLAY "END"
    STOP RUN.
END PROGRAM VLGUNI.
