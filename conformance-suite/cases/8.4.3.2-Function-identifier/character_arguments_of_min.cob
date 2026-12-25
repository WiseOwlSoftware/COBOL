*>--- conformance-case
*> id: character_arguments_of_min
*> rules: [SR-8.4.3.2.3-8, AR-15.63.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of min-argument-of-class-boolean and the other tests that
*> name it: each function has an argument of the number, class, category
*> and type that its definition asks for (§2023:8.4.3.2.3 SR8). The
*> flagged tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. CHARACTE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE "AB".
01 BO PIC 1(3) VALUE B"101".
01 OB USAGE OBJECT REFERENCE.
01 PT USAGE POINTER.
01 TDEF TYPEDEF STRONG.
   05 TF PIC X(2).
01 SG TYPE TDEF.
01 E PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MIN (AN AN) TO E
    DISPLAY "MIN " E
    STOP RUN.
