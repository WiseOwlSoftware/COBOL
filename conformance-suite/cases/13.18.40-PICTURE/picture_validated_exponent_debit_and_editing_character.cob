*>--- conformance-case
*> id: picture_validated_exponent_debit_and_editing_character
*> rules: [GR-13.18.40.4-15]
*> accept: {from: 2023}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:13.18.40.4 GR15: "The symbol 'E' represents a character position
*> that will be checked to contain the character 'E'." "the character
*> positions corresponding to the symbols 'CR' and 'DB' will be checked to
*> contain valid sign characters as defined in Table 8" "es If the FOR
*> clause is not specified, the character position (s) corresponding to
*> character-1 shall be checked to contain literal-1."
*> The digits after the point of ZZ.ZZ are numeric; the one of **.* is
*> numeric or, when the content is zero, an asterisk ("the rightmost digit
*> position after the decimal point position"). Lines 1 and 2 hold contents each
*> picture allows (12DB and 12 with two spaces, literal-2 and literal-3);
*> in lines 3 and 4 every item has a character its symbol does not allow. A
*> compiler that does not check one of the symbols prints a period in its
*> place there.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALSYMB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  REC.
    05  F1 PIC 9.9E+9.
    05  F2 PIC 99DB.
    05  F3 PIC ZZ.ZZ.
    05  F4 PIC **.*.
    05  F5 PIC 99T99 EDITING T IS "::".
    05  F6 PIC 99L EDITING L FOR NEGATIVE IS "CR"
                             POSITIVE IS "OK".
01  REC-X REDEFINES REC PIC X(29).
01  MARKS.
    05  PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR F1
              VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT FOR F1.
    05  PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR F2
              VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT FOR F2.
    05  PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR F3
              VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT FOR F3.
    05  PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR F4
              VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT FOR F4.
    05  PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR F5
              VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT FOR F5.
    05  PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR F6
              VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT FOR F6.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "1.5E+312DB 1.25**.*12::3412CR" TO REC-X
    PERFORM CHECK-P.
    MOVE "1.5E-312  12.05*1.212::3412OK" TO REC-X
    PERFORM CHECK-P.
    MOVE "1.5X+312CR01.25**.012:;3412DB" TO REC-X
    PERFORM CHECK-P.
    MOVE "1.5 +312D  1.2 01.212  3412  " TO REC-X
    PERFORM CHECK-P.
    STOP RUN.
CHECK-P.
    MOVE ALL "?" TO MARKS
    VALIDATE REC
    DISPLAY MARKS.
