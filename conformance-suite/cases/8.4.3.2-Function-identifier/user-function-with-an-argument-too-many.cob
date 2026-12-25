*>--- conformance-case
*> id: user-function-with-an-argument-too-many
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    SR-14.8.2.1-p1, 2014-SR-14.8.1-p1, 2002-SR-14.7.1-p1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The function and its formal parameters are described in the
*>    compilation group, so the text shows that the argument does not
*>    conform"}
*> control: function_arguments_of_the_number_and_description_asked_control
*> source-format: free
*>---
*> "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of
*> that intrinsic function", for user-defined functions in the rules of
*> conformance for parameters (§2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8,
*> §2002:8.4.2.2.2 SR6).
*> The number: "The number of arguments in the activating element shall be
*> equal to the number of formal parameters in the activated element"
*> (§2023:14.8.2.1, §2014:14.8.1, §2002:14.7.1). FARGN has one formal
*> parameter.
IDENTIFICATION DIVISION.
FUNCTION-ID. FARGN.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING P RETURNING R.
MAIN-P.
    ADD 1 P GIVING R
    GOBACK.
END FUNCTION FARGN.
IDENTIFICATION DIVISION.
FUNCTION-ID. FARGX.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
01 R PIC X(6).
PROCEDURE DIVISION USING P RETURNING R.
MAIN-P.
    STRING "(" P ")" DELIMITED BY SIZE INTO R
    GOBACK.
END FUNCTION FARGX.
IDENTIFICATION DIVISION.
FUNCTION-ID. FARGT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-ONE TYPEDEF STRONG.
  05 T-A PIC X(2).
LINKAGE SECTION.
01 P TYPE T-ONE.
01 R PIC X(4).
PROCEDURE DIVISION USING P RETURNING R.
MAIN-P.
    STRING "<" T-A OF P ">" DELIMITED BY SIZE INTO R
    GOBACK.
END FUNCTION FARGT.
IDENTIFICATION DIVISION.
PROGRAM-ID. FARGMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION FARGN
    FUNCTION FARGX
    FUNCTION FARGT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-ONE TYPEDEF STRONG.
  05 T-A PIC X(2).
01 T-TWO TYPEDEF STRONG.
  05 T-A PIC X(2).
01 N4 PIC 9(4) VALUE 41.
01 X4 PIC X(4) VALUE "ABCD".
01 Z4 PIC Z(3)9 VALUE "  41".
01 G1 TYPE T-ONE.
01 G2 TYPE T-TWO.
01 E PIC Z(3)9.
01 X6 PIC X(6).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "GH" TO T-A OF G1
    MOVE "IJ" TO T-A OF G2
    MOVE FUNCTION MOD(7 4) TO E
    DISPLAY "MOD   " E
    MOVE FUNCTION FARGN(N4 N4) TO E *> <<
    DISPLAY "FARGN " E
    MOVE FUNCTION FARGX(X4) TO X6
    DISPLAY "FARGX " X6
    MOVE FUNCTION FARGT(G1) TO X6
    DISPLAY "FARGT " X6
    STOP RUN.
END PROGRAM FARGMAIN.
