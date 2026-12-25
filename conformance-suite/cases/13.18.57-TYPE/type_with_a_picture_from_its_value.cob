*>--- conformance-case
*> id: type_with_a_picture_from_its_value
*> rules: [2014-GR-13.18.57.3-3, GR-13.18.57.4-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:13.18.57.4 GR3: "When the description of type-name-1 includes an
*> implicit PICTURE clause derived from a VALUE clause, that implicit
*> PICTURE clause becomes part of the description of the subject of the
*> entry." The rule is §2014:13.18.57.3 GR3.
*> The type has VALUE "ABC" and no PICTURE clause, so its items have three
*> characters. V takes the value of the type. W has a VALUE clause of its
*> own of two characters: its value is that one, and its picture is still
*> the type's, so a space follows. A compiler that derives a picture of W
*> from its own value gives W two characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPEVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T TYPEDEF VALUE "ABC".
01  V TYPE T.
01  W TYPE T VALUE "XY".
01  X PIC X(5).
01  E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH (V) TO E
    MOVE V TO X
    DISPLAY E " [" X "]"
    MOVE FUNCTION LENGTH (W) TO E
    MOVE W TO X
    DISPLAY E " [" X "]"
    STOP RUN.
