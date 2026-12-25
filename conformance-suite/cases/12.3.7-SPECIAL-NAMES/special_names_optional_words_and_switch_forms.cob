*>--- conformance-case
*> id: special_names_optional_words_and_switch_forms
*> rules: [FMT-12.3.7.2, 2014-FMT-12.3.6.1, GR-12.3.7.4-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:12.3.7.2 (§2014:12.3.6.1): the words FOR, IS, ARE, SIGN, WITH, STATUS and CHARACTERS are not underlined, so each is
*> optional. SNFMAIN leaves each of them out in at least one clause, and FOR in the CLASS clause and in the SYMBOLIC
*> CHARACTERS clause, before ALPHANUMERIC and before NATIONAL.
*> The entry of a switch is a mnemonic-name with neither phrase, one phrase or both, or the phrases without a mnemonic-name;
*> the ON and the OFF phrase stand in either order. SNFMAIN has the mnemonic-name, OFF and ON; SNFONE the mnemonic-name and
*> ON; SNFNONE the phrase OFF and no mnemonic-name; SNFBARE the mnemonic-name alone.
*> The effects: B comes before A in the sequences of the program; the classes hold the digits; the symbolic-characters of one
*> ordinal position are equal and those of two are not; the currency string takes the place of the symbol; a switch has the
*> status that SET gave it. The status of the switch where no SET of that program ran is the implementor's, so SNFNONE shows
*> only that it is one of the two.
*> Fails if a word is required, or a form of the entry is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. SNFMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    COLLATING SEQUENCE AL NL.
SPECIAL-NAMES.
    ALPHABET AL "B" "A"
    ALPHABET NL FOR NATIONAL N"B" N"A"
    CLASS CL "0" THRU "9"
    CLASS CX ALPHANUMERIC "0" THRU "9"
    CLASS NC NATIONAL N"0" THRU N"9"
    CURRENCY "EUR" PICTURE SYMBOL "U"
    SUITE-SWITCH SW-M OFF SW-OFF ON SW-ON
    SYMBOLIC S1 66 S2 50
    SYMBOLIC S3 66
    SYMBOLIC FOR NATIONAL N1 66 N2 50
    SYMBOLIC ALPHANUMERIC S4 66
    SYMBOLIC NATIONAL N3 66.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
01 X4 PIC X(4) VALUE "1984".
01 N4 PIC N(4) VALUE N"1984".
01 X1 PIC X.
01 X2 PIC X.
01 NN PIC N.
01 E  PIC U9.
PROCEDURE DIVISION.
MAIN-P.
    IF XA > "B" AND NA > N"B" DISPLAY "B BEFORE A" END-IF
    IF X4 IS CL AND X4 IS CX AND N4 IS NC DISPLAY "DIGITS" END-IF
    IF XA IS CL OR XA IS CX OR NA IS NC DISPLAY "LETTERS IN THE CLASS" END-IF
    MOVE S1 TO X1
    MOVE S2 TO X2
    MOVE N1 TO NN
    IF X1 = S3 AND X1 NOT = X2 DISPLAY "SYMBOLIC" END-IF
    IF NN = N1 AND NN NOT = N2 DISPLAY "SYMBOLIC NATIONAL" END-IF
    MOVE N3 TO NN
    IF X1 = S4 AND X2 NOT = S4 AND NN = N1 AND NN NOT = N2 DISPLAY "SYMBOLIC WITHOUT FOR" END-IF
    MOVE 5 TO E
    DISPLAY E
    SET SW-M TO ON
    IF SW-ON AND NOT SW-OFF DISPLAY "ON" END-IF
    SET SW-M TO OFF
    IF SW-OFF AND NOT SW-ON DISPLAY "OFF" END-IF
    CALL "SNFONE"
    CALL "SNFNONE"
    CALL "SNFBARE"
    STOP RUN.
END PROGRAM SNFMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SNFONE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-SWITCH IS SW-M ON STATUS IS SW-ON.
PROCEDURE DIVISION.
MAIN-P.
    SET SW-M TO ON
    IF SW-ON DISPLAY "ONE: ON" END-IF
    GOBACK.
END PROGRAM SNFONE.
IDENTIFICATION DIVISION.
PROGRAM-ID. SNFNONE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-SWITCH OFF STATUS IS SW-OFF.
PROCEDURE DIVISION.
MAIN-P.
    IF SW-OFF OR NOT SW-OFF DISPLAY "NONE: OFF OR NOT" END-IF
    GOBACK.
END PROGRAM SNFNONE.
IDENTIFICATION DIVISION.
PROGRAM-ID. SNFBARE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-SWITCH IS SW-M.
PROCEDURE DIVISION.
MAIN-P.
    SET SW-M TO OFF
    DISPLAY "BARE: SET"
    GOBACK.
END PROGRAM SNFBARE.
