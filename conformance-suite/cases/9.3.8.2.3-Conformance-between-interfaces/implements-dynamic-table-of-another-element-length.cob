*>--- conformance-case
*> id: implements-dynamic-table-of-another-element-length
*> rules: [GR-9.3.8.2.3-p4, 2014-GR-9.3.8.1.2-p3]
*> flag: {kind: syntax, at: {from: 2014}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-dynamic-table-of-another-element-length-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:9.3.8.2.3, last paragraph (§2014:9.3.8.1.2 p3): "Variable-length groups conform if they are compatible groups,
*> and all variable-length data items correspond to variable-length data items".
*> Compatible groups have matching tables, and "Two corresponding tables match when the byte length of their elements is
*> equal and their elements are compatible" (§2023:8.5.1.12.3, §2014:8.5.1.9.2). Both tables E have a dynamic capacity
*> and stand at one position; the elements have two characters in the prototype and three in the method. Fails if it is
*> only asked whether each variable-length item has one opposite it.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD42I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 F PIC X(4).
   05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
PROCEDURE DIVISION USING G.
END METHOD M.
END INTERFACE ICD42I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD42C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD42I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD42I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 F PIC X(4).
   05 E PIC X(3) OCCURS DYNAMIC FROM 1 TO 4.
PROCEDURE DIVISION USING G.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD42C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD42M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD42M.
