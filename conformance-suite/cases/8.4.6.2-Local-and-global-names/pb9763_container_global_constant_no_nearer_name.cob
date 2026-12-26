*>--- conformance-case
*> id: pb9763_container_global_constant_no_nearer_name
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 b) 1. (§2014:8.4.5.1, §2002:8.4.5.1): a constant of the containing program that no nearer program
*> declares is the referenced item, in every clause that takes a literal. A member of a type declaration "may be referenced only as
*> subordinate" to an item of the type (§2023:13.18.58.4 GR1), so KM of the unused type T hides nothing: KM is PB9763SO's 2.
*>   A PIC X(KM) VALUE KV is [ok]. OT, with O OCCURS KM TIMES, has 2 characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763SO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KM CONSTANT IS GLOBAL AS 2.
01 KV CONSTANT IS GLOBAL AS "ok".
PROCEDURE DIVISION.
    CALL "PB9763SI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763SI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(KM) VALUE KV.
01 T IS TYPEDEF.
   02 KM PIC X(7).
01 OT.
   02 O PIC X OCCURS KM TIMES.
PROCEDURE DIVISION.
    DISPLAY "[" A "] " FUNCTION LENGTH(OT)
    EXIT PROGRAM.
END PROGRAM PB9763SI.
END PROGRAM PB9763SO.
