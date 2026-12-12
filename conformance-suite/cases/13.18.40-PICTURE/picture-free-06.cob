*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb492-national-edited-literal-class
*> rules: [SR-13.18.40.3-9]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.3 SR9, first sentence: "If USAGE IS NATIONAL is specified for the subject of
*> the entry or if character-string-1 contains the symbol 'N', literal-1, literal-2, and literal-3
*> shall be national literals. Otherwise, literal1, literal-2, and literal-3 shall be alphanumeric
*> literals." Character-string-1 here contains 'N', so literal-1 shall be a national literal and the
*> alphanumeric ":" is refused - COBOL1955. The legal spelling, N":", is
*> conformance:cases/13.18.40-PICTURE/pb492_national_edited_editing.
*> reject-at names 2023 ONLY because the PICTURE EDITING phrase is itself a COBOL-2023 introduction:
*> below 2023 this program is rejected by the phrase's own COBOL0900 introduction gate
*> (conformance:cases/13.18.40-PICTURE/pb490-picture-editing-at-85), which is a different rule and a different code.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB492SR9.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-NE PIC NNTNN EDITING T IS ":".
PROCEDURE DIVISION.
MAIN.
    MOVE N"ABCD" TO W-NE
    STOP RUN.
*>--- test
*> id: pb492-picture-editing-literal-over-50
*> rules: [SR-13.18.40.3-9]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.40.3 SR9, second sentence: "The total number of characters in literal-1,
*> literal-2, or literal-3 shall not exceed 50." literal-1 below is 51 characters, so the entry is
*> refused - COBOL1594. (A 50-character literal passes this rule and then meets the separate P14
*> multi-character render GAP, COBOL0899 - kb/Work PB491 - so the BOUNDARY is what this fixture
*> pins: at 51 the SR9 diagnostic is present.) SR9's FIRST sentence, the literal CLASS, is
*> conformance:cases/13.18.40-PICTURE/pb492-national-edited-literal-class (COBOL1955).
*> reject-at names 2023 ONLY because the PICTURE EDITING phrase is itself a COBOL-2023 introduction:
*> below 2023 the program is rejected by the phrase's own COBOL0900 introduction gate.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB492L50.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-1 PIC 99T99 EDITING T IS ":::::::::::::::::::::::::::::::::::::::::::::::::::".
PROCEDURE DIVISION.
MAIN.
    MOVE 1230 TO W-1
    STOP RUN.
*>--- test
*> id: pb778-editing-literal-not-alphanumeric
*> rules: [SR-13.18.40.3-9]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR9: "... Otherwise, literal-1, literal-2, and
      *> literal-3 shall be alphanumeric literals."  The literal-position
      *> operand may be written as a constant-name (13.10.3 SR2), but the
      *> literal KN stands for (13.10.4 GR1) is the NUMERIC literal 7, and
      *> a numeric literal is not an alphanumeric literal: COBOL1955.
      *> Before kb/Work PB778 a numeric literal-1 was inserted as its
      *> source text with no diagnostic, and the constant-name spelling
      *> did not parse at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB778NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KN CONSTANT AS 7.
       01 E1 PIC 99T99 EDITING T IS KN.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb778_editing_literal_positions
*> rules: [SR-13.18.40.3-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> The PICTURE EDITING phrase's literal-1, literal-2 and literal-3
      *> are LITERAL POSITIONS (kb/Work PB778).  ISO 13.18.40.2 Format 1:
      *>     EDITING character-1 { IS literal-1
      *>                         | FOR { NEGATIVE IS literal-2
      *>                               | POSITIVE IS literal-3 } }
      *> 13.10.3 SR2: "constant-name-1 may be used anywhere that a format
      *> specifies a literal"; 8.3.3.6.3 SR1: "A figurative constant may
      *> be used whenever 'literal' appears in a format"; a symbolic-
      *> character is a figurative (8.3.3.6.2 Format 7).  The operands
      *> were the narrow grammar `literal`, so a constant-name was a PARSE
      *> error, and the figuratives and concatenations it did admit were
      *> inserted as their SOURCE TEXT ("SPACE", "-"&"/").
      *>
      *> DERIVATION.  Each item receives 1234 (E6: -123 then +123; E7:
      *> N"ABCD"); T inserts literal-1 at its position (13.18.40.5 rule 3):
      *>   E1 IS KC        - KC is the literal ":" (13.10.4 GR1)  12:34
      *>   E2 IS SPACE     - one character (8.3.3.6.4 GR3b)       12 34
      *>   E3 IS "-" & "/" - the folded literal "-/" (8.8.3.3 GR3) 12-/34
      *>   E4 IS ALL "<>"  - literal-1's length (8.3.3.6.4 GR3c)  12<>34
      *>   E5 IS SLASH     - ordinal 48 in the native set is "/"  12/34
      *>   E6 FOR NEGATIVE IS KCR POSITIVE IS KDB - "CR" when negative,
      *>      "DB" when not (13.18.40.4 GR14)            123CR / 123DB
      *>   E7 national subject: QUOTE is a national '"' (8.3.3.6.4 GR1)
      *>                                                        AB"CD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB778ELP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SLASH IS 48.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KC  CONSTANT AS ":".
       01 KCR CONSTANT AS "CR".
       01 KDB CONSTANT AS "DB".
       01 E1 PIC 99T99 EDITING T IS KC.
       01 E2 PIC 99T99 EDITING T IS SPACE.
       01 E3 PIC 99T99 EDITING T IS "-" & "/".
       01 E4 PIC 99T99 EDITING T IS ALL "<>".
       01 E5 PIC 99T99 EDITING T IS SLASH.
       01 E6 PIC 999L EDITING L FOR NEGATIVE IS KCR POSITIVE IS KDB.
       01 E7 PIC NNTNN EDITING T IS QUOTE.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1234 TO E1 E2 E3 E4 E5
           MOVE -123 TO E6
           MOVE N"ABCD" TO E7
           DISPLAY "[" E1 "]"
           DISPLAY "[" E2 "]"
           DISPLAY "[" E3 "]"
           DISPLAY "[" E4 "]"
           DISPLAY "[" E5 "]"
           DISPLAY "[" E6 "]"
           MOVE 123 TO E6
           DISPLAY "[" E6 "]"
           DISPLAY "[" E7 "]"
           GOBACK.
END PROGRAM PB778ELP.
*>--- test
*> id: pb492_national_edited_editing
*> rules: [SR-13.18.40.3-9, GR-13.18.40.4-2, GR-13.18.40.4-10, GR-13.18.40.5-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB492 - GR10's CHARACTER-1 LEG of category national-edited (ISO 1989:2023 8.5.2.11,
      *> 13.18.40.4 GR10, 13.18.40.3 SR9; the PICTURE EDITING phrase is COBOL-2023).
      *>
      *> GR10 names TWO ways to make a national picture national-edited: "at least one instance of
      *> character-1 OR one of the symbols from the set 'B', '0', '/'". The B/0// leg is
      *> conformance:{2002,2014,2023}/pb492_national_edited; this fixture is the character-1 leg, which
      *> the compiler used to refuse outright as an invalid PICTURE.
      *>
      *> 13.18.40.3 SR9 decides the literal's CLASS: "If USAGE IS NATIONAL is specified for the subject
      *> of the entry or if character-string-1 contains the symbol 'N', literal-1, literal-2, and
      *> literal-3 shall be national literals." Character-string-1 here contains 'N', so literal-1 is
      *> written N":" / N"-" and NOT ":" - the alphanumeric spelling is
      *> conformance:cases/13.18.40-PICTURE/pb492-national-edited-literal-class (COBOL1955).
      *>
      *> 13.18.40.3 SR12 makes the IS form "a fixed editing sign control symbol", and 13.18.40.5 rule 3
      *> lists it among the SIMPLE INSERTION editing symbols - "the symbols 'B', '0', '/', ',' and, if
      *> literal=1 is specified, character-1" - which is the only editing Table 7 gives this category.
      *> Rule 3 then places it: "the insertion character occupying the same character position in the
      *> edited item as the associated symbol occupies in character-string-1". 13.18.40.4 GR14's 'es'
      *> entry sizes it: "Character-1 in character-string-1 represents a character position into which
      *> the associated literal-1, literal-2, or literal-3 is to be placed. If character-1 is a simple
      *> insertion symbol or a fixed insertion symbol, the size of literal-1 is counted in the size of
      *> the item" - one character here, so each character-1 occurrence is ONE position.
      *>
      *>   NET   NNTNN      EDITING T IS N":" <- N"ABCD" => A B [:] C D       = "AB:CD"  (5)
      *>   NETM  NTNBN      EDITING T IS N"-" <- N"ABC"  => A [-] B [space] C = "A-B C"  (5)
      *>   NET2  N(2)TN(2)  EDITING T IS N"/" <- N"ABCD" => A B [/] C D       = "AB/CD"  (5)
      *> NETM is the mixed leg: GR10's two ways of being national-edited stand in ONE picture, and rule
      *> 3 treats character-1 and 'B' identically - each occupies its own position and inserts its own
      *> character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB492NED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NET      PIC NNTNN EDITING T IS N":".
       01 NETM     PIC NTNBN EDITING T IS N"-".
       01 NET2     PIC N(2)TN(2) EDITING T IS N"/".
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"ABCD" TO NET
           MOVE N"ABC" TO NETM
           MOVE N"ABCD" TO NET2
           DISPLAY "NET=[" NET "]"
           DISPLAY "NETM=[" NETM "]"
           DISPLAY "NET2=[" NET2 "]"
      *> Class national (8.5.2.1 Table 2): the edited image compares against a national literal.
           IF NET = N"AB:CD" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO"
           GOBACK.
END PROGRAM PB492NED.
