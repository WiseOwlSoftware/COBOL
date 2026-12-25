*>--- conformance-case
*> id: value_content_validation_ranges_and_words
*> rules: [SR-13.18.63.3-36, GR-13.18.63.4-24]
*> accept: {from: 2023}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:13.18.63.3 SR36 applies SR10, SR17 and SR28 to a content
*> validation entry: boolean literals for a boolean item, "The words VALUE
*> and VALUES are equivalent" and "The words THROUGH and THRU are
*> equivalent". GR24 applies GR18: the range "includes literal-1,
*> literal-2, and all algebraic values between literal-1 and literal-2"
*> (§2023:14.7.8 GR1).
*> N and M have the same range with the two spellings of each word. E is an
*> item with no error on content and X is one with an error. A compiler
*> that leaves out an end of the range prints X for -10 or 20; one that
*> ignores the sign prints X for 0 or E for -11.
IDENTIFICATION DIVISION.
PROGRAM-ID. CONTRNG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R.
    05  N PIC S99.
        88  VALUE -10 THRU 20 VALID.
    05  M PIC S99.
        88  VALUES -10 THROUGH 20 VALID.
    05  B PIC 1(2).
        88  VALUE B"01" B"10" VALID.
01  SN PIC X
    VALIDATE-STATUS "E" WHEN NO ERROR ON CONTENT FOR N
    VALIDATE-STATUS "X" WHEN ERROR ON CONTENT FOR N.
01  SM PIC X
    VALIDATE-STATUS "E" WHEN NO ERROR ON CONTENT FOR M
    VALIDATE-STATUS "X" WHEN ERROR ON CONTENT FOR M.
01  SB PIC X
    VALIDATE-STATUS "E" WHEN NO ERROR ON CONTENT FOR B
    VALIDATE-STATUS "X" WHEN ERROR ON CONTENT FOR B.
PROCEDURE DIVISION.
MAIN-P.
    MOVE -10 TO N M
    MOVE B"01" TO B
    VALIDATE R
    DISPLAY "FIRST END " SN SM SB
    MOVE 20 TO N M
    MOVE B"10" TO B
    VALIDATE R
    DISPLAY "LAST END  " SN SM SB
    MOVE 0 TO N M
    MOVE B"11" TO B
    VALIDATE R
    DISPLAY "BETWEEN   " SN SM SB
    MOVE -11 TO N M
    MOVE B"00" TO B
    VALIDATE R
    DISPLAY "BELOW     " SN SM SB
    MOVE 21 TO N M
    VALIDATE R
    DISPLAY "ABOVE     " SN SM SB
    STOP RUN.
