*>--- conformance-case
*> id: invoke-returning-incompatible-variable-length-group
*> rules: [SR-14.8.3.2-p3, 2014-SR-14.8.2.1-p3]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: invoke-returning-incompatible-variable-length-group-control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:14.8.3.2 and §2014:14.8.2.1: "If either the sending or the receiving operand is a variable length group, the
*> sending operand and the receiving operand shall be compatible", here in the RETURNING phrase of an INVOKE statement
*> on an object reference described with a class-name. Two dynamic-length items correspond "if they start at the same
*> relative byte positions within their groups" (§2023:8.5.1.12.2, §2014:8.5.1.9.1). LD of the method starts after three
*> bytes, HD of the invoking program after two, so the groups are not compatible.
*> A compiler that compares the returning items of a CALL statement only accepts the line.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2VKX INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. GIVE.
DATA DIVISION.
LINKAGE SECTION.
01 LG.
   05 LP PIC X(3).
   05 LD PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION RETURNING LG.
    MOVE "RET" TO LP
    MOVE "VWXYZ" TO LD.
END METHOD GIVE.
END OBJECT.
END CLASS P7D2VKX.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2VPX.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P7D2VKX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE P7D2VKX.
01 H.
   05 HP PIC X(2).
   05 HD PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE P7D2VKX "NEW" RETURNING O
    INVOKE O "GIVE" RETURNING H *> <<
    DISPLAY "[" HP "][" HD "]"
    STOP RUN.
END PROGRAM P7D2VPX.
