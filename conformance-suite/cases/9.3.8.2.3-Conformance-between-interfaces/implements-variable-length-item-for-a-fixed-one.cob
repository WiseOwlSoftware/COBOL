*>--- conformance-case
*> id: implements-variable-length-item-for-a-fixed-one
*> rules: [GR-9.3.8.2.3-p4, 2014-GR-9.3.8.1.2-p3]
*> flag: {kind: syntax, at: {from: 2014}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-variable-length-group-does-not-correspond-control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:9.3.8.2.3, last paragraph: "Variable-length groups conform if they are compatible groups, and all
*> variable-length data items correspond to variable-length data items".
*> The item T has a fixed length in the prototype and a dynamic length in the method. S has a variable length in both,
*> so both items are variable-length groups.
*> Fails if a compiler looks only for what corresponds to the variable-length items of the prototype.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD44I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 S PIC X DYNAMIC LENGTH LIMIT IS 8.
   05 T PIC X(4).
PROCEDURE DIVISION USING G.
END METHOD M.
END INTERFACE ICD44I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD44C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD44I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD44I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 S PIC X DYNAMIC LENGTH LIMIT IS 8.
   05 T PIC X DYNAMIC LENGTH LIMIT IS 4.
PROCEDURE DIVISION USING G.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD44C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD44M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD44M.
