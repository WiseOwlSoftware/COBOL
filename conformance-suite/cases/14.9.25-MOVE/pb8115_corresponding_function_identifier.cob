*>--- conformance-case
*> id: pb8115_corresponding_function_identifier
*> rules: [SR-14.9.25.3-12, 2002-SR-14.8.24.2-10, 2014-SR-14.9.24.2-12, SR-14.9.2.3-6, 2002-SR-14.8.2.2-6,
*>    2014-SR-14.9.2.2-6, SR-14.9.44.3-6, 2002-SR-14.8.40.2-6, 2014-SR-14.9.40.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The operands of the CORRESPONDING phrase are identifiers that reference group items: MOVE (§2023:14.9.25.3 SR12;
*> §2014:14.9.24.2 SR12; §2002:14.8.24.2 SR10), ADD (§2023:14.9.2.3 SR6) and SUBTRACT (§2023:14.9.44.3 SR6). A function-identifier
*> is an identifier and references a temporary data item described as the function's returning item (§2023:8.4.3.2.4 GR1), here a
*> group; an inline method invocation is one too (§2023:8.4.3.4.4 GR1). The names of the returned group's items correspond with the
*> receiving group's.
*> Expected: B alone corresponds. MOVE gives B = 09 and leaves Q = 30; ADD 09 gives 18; SUBTRACT 09 gives 09; the method's
*> B = 44 is moved. The function is activated once for each statement (CALLED before each line).
*> WHY IT CAN FAIL: an operand position that takes only a data-name refuses the function-identifier.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8115CF.
DATA DIVISION.
LINKAGE SECTION.
01 R.
   05 A PIC 9(2).
   05 B PIC 9(2).
PROCEDURE DIVISION RETURNING R.
MAIN-F.
    DISPLAY "CALLED"
    MOVE "0509" TO R
    GOBACK.
END FUNCTION PB8115CF.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8115C.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB8115CC
    FUNCTION PB8115CF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 B PIC 9(2).
   05 Q PIC 9(2) VALUE 30.
PROCEDURE DIVISION.
MAIN-P.
    MOVE CORRESPONDING FUNCTION PB8115CF TO T
    DISPLAY "MOVE " T
    ADD CORRESPONDING FUNCTION PB8115CF TO T
    DISPLAY "ADD " T
    SUBTRACT CORRESPONDING FUNCTION PB8115CF FROM T
    DISPLAY "SUBTRACT " T
    MOVE ZERO TO B
    MOVE CORR PB8115CF TO T
    DISPLAY "WORD OMITTED " T
    MOVE CORRESPONDING PB8115CC :: "GETGROUP" TO T
    DISPLAY "METHOD " T
    STOP RUN.
END PROGRAM PB8115C.

IDENTIFICATION DIVISION.
CLASS-ID. PB8115CC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. GETGROUP.
DATA DIVISION.
LINKAGE SECTION.
01 R.
   05 B PIC 9(2).
   05 Z PIC 9(2).
PROCEDURE DIVISION RETURNING R.
MAIN-M.
    MOVE "4400" TO R.
END METHOD GETGROUP.
END FACTORY.
END CLASS PB8115CC.
