*>--- conformance-case
*> id: implements-variable-length-group-does-not-correspond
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
*> The dynamic-length item T of the prototype corresponds to the item T of the method, which has a fixed length. S has
*> a variable length in both, so both items are variable-length groups.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD36I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 S PIC X DYNAMIC LENGTH LIMIT IS 8.
   05 T PIC X DYNAMIC LENGTH LIMIT IS 4.
PROCEDURE DIVISION USING G.
END METHOD M.
END INTERFACE ICD36I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD36C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD36I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD36I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 G.
   05 S PIC X DYNAMIC LENGTH LIMIT IS 8.
   05 T PIC X(4).
PROCEDURE DIVISION USING G.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD36C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD36M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD36M.
