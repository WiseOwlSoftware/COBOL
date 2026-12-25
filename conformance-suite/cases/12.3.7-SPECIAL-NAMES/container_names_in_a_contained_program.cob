*>--- conformance-case
*> id: container_names_in_a_contained_program
*> rules: [GR-12.3.7.4-1, 2014-GR-12.3.6.3-1, 2002-GR-12.2.6.3-1,
*>    SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
*> accept: {from: 2002}
*> requires: [A.3-37]
*> source-format: free
*>---
*> §2023:12.3.7.4 GR1 (§2014:12.3.6.3 GR1 and §2002:12.2.6.3 GR1 the same): "The condition-names, mnemonic-names, locale-names,
*> class-names, currency signs and symbols, alphabet-names, and symbolic-characters specified in the SPECIAL-NAMES paragraph
*> of the containing source unit may be referenced from any directly or indirectly contained source unit." The contained programs
*> S23CNIN and S23CNSI have no SPECIAL-NAMES paragraph. S23CNIN sorts a table by the alphabet AL of its container, B before A
*> before C, where the native order gives A first, and moves the symbolic-character SYM-B, the character of ordinal position 1
*> of AL, which is B (GR7 k, GR11). The VALUE clause of its item Y names SYM-B too: such names "may be
*> referenced only by statements and entries" of those elements (§2023:8.4.6.1), so an entry may do so.
*> S23CNSI sets the switch by the mnemonic-name of its container and reads its two condition-names.
*> Fails if one of the names is unknown in the contained program or has another meaning there.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CNOUT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS "B" "A" "C"
    SYMBOLIC CHARACTERS SYM-B IS 1 IN AL.
PROCEDURE DIVISION.
MAIN-P.
    CALL "S23CNIN"
    CALL "S23CNSW"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CNIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 3 TIMES.
01 X PIC X VALUE "?".
01 Y PIC X VALUE SYM-B.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "C" TO E (1)
    MOVE "A" TO E (2)
    MOVE "B" TO E (3)
    SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS AL
    DISPLAY "ALPHABET " T
    MOVE SYM-B TO X
    DISPLAY "SYMBOLIC-CHARACTER " X
    DISPLAY "VALUE CLAUSE " Y
    GOBACK.
END PROGRAM S23CNIN.
END PROGRAM S23CNOUT.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CNSW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-SWITCH IS SW-ONE ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
PROCEDURE DIVISION.
MAIN-P.
    CALL "S23CNSI"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CNSI.
PROCEDURE DIVISION.
MAIN-P.
    SET SW-ONE TO ON
    IF SW-ON AND NOT SW-OFF DISPLAY "SWITCH ON" ELSE DISPLAY "SWITCH NOT ON" END-IF
    SET SW-ONE TO OFF
    IF SW-OFF AND NOT SW-ON DISPLAY "SWITCH OFF" ELSE DISPLAY "SWITCH NOT OFF" END-IF
    GOBACK.
END PROGRAM S23CNSI.
END PROGRAM S23CNSW.
