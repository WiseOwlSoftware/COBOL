*>--- conformance-case
*> id: validate_passes_over_pointers_and_references
*> rules: [2014-GR-13.18.60.3-3, GR-13.18.60.4-3, 2014-GR-14.9.46.3-2, GR-14.9.50.4-2,
*>    SR-13.18.60.3-14,
*>    2014-SR-13.18.60.2-14]
*> accept: {from: 2014}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2014:13.18.60.3 GR3: "A data item with usage index, object reference,
*> pointer, function-pointer, or program-pointer is ignored by the VALIDATE
*> statement". R holds one of each of the last four, all null, and the valid
*> number A. No item fails its check, so the group and the number are both
*> without an error. A compiler that takes the content of such an item to be
*> invalid on format shows E for the group; one that does not validate the
*> group leaves the asterisks.
IDENTIFICATION DIVISION.
FUNCTION-ID. VALPTRSF.
DATA DIVISION.
LINKAGE SECTION.
01 Z PIC 9.
PROCEDURE DIVISION RETURNING Z.
P1.
    MOVE 1 TO Z
    GOBACK.
END FUNCTION VALPTRSF.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALPTRS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION VALPTRSF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TT TYPEDEF STRONG.
   05 DP USAGE POINTER.
   05 PP USAGE PROGRAM-POINTER.
   05 FP USAGE FUNCTION-POINTER TO VALPTRSF.
   05 OB USAGE OBJECT REFERENCE.
   05 A PIC 9(2).
01 R TYPE TT.
01 M.
   05 M1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR R
               VALIDATE-STATUS "V" WHEN NO ERROR FOR R.
   05 M2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A OF R
               VALIDATE-STATUS "V" WHEN NO ERROR FOR A OF R.
PROCEDURE DIVISION.
MAIN-P.
    SET DP OF R TO NULL
    SET PP OF R TO NULL
    SET FP OF R TO NULL
    SET OB OF R TO NULL
    MOVE 12 TO A OF R
    MOVE "**" TO M
    VALIDATE R
    DISPLAY M
    STOP RUN.
END PROGRAM VALPTRS.
