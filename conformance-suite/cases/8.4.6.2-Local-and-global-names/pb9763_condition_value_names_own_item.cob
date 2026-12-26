*>--- conformance-case
*> id: pb9763_condition_value_names_own_item
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> PB9763Z4O declares the GLOBAL constant KG = "O". PB9763Z4I, contained in it, declares KG as a data item, so VALUE KG of the condition-name C
*> names no constant. The program is accepted, with the constant's value, only if the containing program's KG is taken.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763Z4O.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG CONSTANT IS GLOBAL AS "O".
PROCEDURE DIVISION.
    CALL "PB9763Z4I"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763Z4I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG PIC X VALUE "I".
01 A PIC X.
   88 C VALUE KG.
PROCEDURE DIVISION.
    EXIT PROGRAM.
END PROGRAM PB9763Z4I.
END PROGRAM PB9763Z4O.
