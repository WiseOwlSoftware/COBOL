*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb206-value-oversize-elementary
*> rules: [SR-13.18.63.3-4]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR4, sentence 2: "Alphanumeric literals in the VALUE clause of an elementary item shall
      *> not exceed the size indicated by an explicit PICTURE clause."  E1's PICTURE indicates two character
      *> positions and "ABCD" is four.
      *> THE SIBLING kb/Work PB206's note did not claim, found by re-probing the mechanism on c86e0bf1: the
      *> ELEMENTARY sentence of the same rule was unenforced too, and silently truncated - `DISPLAY E1` printed
      *> AB.  Its national (SR5 sentence 2) and boolean (SR10 sentence 2) twins were both implemented, which is
      *> the two-arm-dispatch shape with the third arm missing; all three now come from ONE screen
      *> (DataBinder.ValidateValueCategory), measured against ONE size - the one its ValueSubject
      *> descriptor carries (kb/Work PB598).  THIS FIXTURE IS HALF THE DRIFT PROOF for that
      *> descriptor: sentence 2 names AN ELEMENTARY ITEM, so withholding the size from a
      *> CONDITION-NAME subject - which no sentence of SR4 names - must not withhold it here.
      *> The other half is 85/pb598_condition_name_value_size, which must stay green.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC X(2) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY E1
           STOP RUN.
*>--- test
*> id: pb4610-value-oversize-numeric-edited
*> rules: [SR-13.18.63.3-4]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR4: "Alphanumeric literals in the VALUE clause of an elementary item shall not exceed
      *> the size indicated by an explicit PICTURE clause."  A numeric-edited item of usage DISPLAY is of
      *> class alphanumeric (8.5.2.1), so SR7 admits an alphanumeric literal for it and this sentence measures
      *> that literal against the EDITED picture: ZZ9 is three character positions and "ABCDEF" is six.
      *> THE SENTENCE IS NOT A COBOL-2023 RULE.  It is the same in ISO/IEC 1989:2002 (SR4), the 2014 FCD (SR4)
      *> and 2023; Annex E.2 item 27 describes the content of a literal that fits, not this length rule.
      *> kb/Work PB4610: the compiler refused this program at 2023 only (COBOL1570) and compiled it clean at
      *> 2002 and 2014, where the literal was silently truncated.  1985: no text is held, the 2002 Annex F.1
      *> list of 1985-to-2002 changes names no VALUE-literal size change, and the alphanumeric arm of the same
      *> sentence (COBOL1740) is already refused at 85, so this is refused at every edition too.
      *> The conforming boundary - a literal of exactly the edited size - is pinned by
      *> pb4610_value_size_numeric_edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4610N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE PIC ZZ9 VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY NE
           STOP RUN.
*>--- test
*> id: pb94-value-numeric-on-alphanumeric
*> rules: [SR-13.18.63.3-4]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR4: "If the item is of category alphabetic, alphanumeric, or alphanumeric-edited literals in
      *> the VALUE clause shall be alphanumeric literals" - a numeric literal on a PIC X item (the --permissive vendor
      *> leniency stores its characters as MOVE would, with a warning). kb/Work PB94.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB94N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE 12.
       PROCEDURE DIVISION.
           DISPLAY X.
           STOP RUN.
*>--- test
*> id: pb206-group-value-numeric-literal
*> rules: [SR-13.18.63.3-4, SR-13.18.63.3-13]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR13, sentence 1: "If the VALUE clause is specified at the group level, literal-1 shall
      *> be of the same category as the group item or shall be a figurative constant that is permitted in a MOVE
      *> statement to a receiving item of that category."  GN carries no GROUP-USAGE clause, is not strongly
      *> typed and is not a variable-length group, so it IS an alphanumeric group item (13.18.29.4 GR3) and
      *> 8.5.2.1 gives it "class and category alphanumeric".  1234 is a NUMERIC literal and is not a figurative
      *> constant, so it is neither of the two things SR13 admits.  (SR4's first sentence says the same of the
      *> same subject - "If the item is of category alphabetic, alphanumeric, or alphanumeric-edited literals in
      *> the VALUE clause shall be alphanumeric literals" - and SR16 carries SR13 to the format 2 VALUE.)
      *> MEASURED BEFORE THIS SCREEN (kb/Work PB206, on c86e0bf1): this program compiled CLEAN and left N1 and
      *> N2 both SPACES - the VALUE silently lost, because 13.18.63.4 GR5's area deposit is defined over the
      *> operand's CHARACTERS and a numeric literal has none.  That is also why this arm is an error on BOTH
      *> dialect axes where the ELEMENTARY SR4-sentence-1 violation is a --permissive warning: the leniency
      *> promises the literal's digits are stored as MOVE would store them, and over a group area they are not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN VALUE 1234.
          05 N1 PIC X(2).
          05 N2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY N1
           STOP RUN.
*>--- test
*> id: pb206-national-group-value-oversize
*> rules: [SR-13.18.63.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR5, sentence 3: "National literals in the VALUE clause of a national group item shall
      *> not exceed the size of the group item."  GD carries GROUP-USAGE NATIONAL, so 8.5.2.1 gives it "class
      *> and category national" and 13.18.29.4 GR2b treats it as though it were PICTURE N(m) with m its four
      *> national positions - P1's two plus P2's two.  N"ABCDEF" is six.
      *> MEASURED BEFORE THIS SCREEN (kb/Work PB206, on c86e0bf1): compiled CLEAN, P1 = AB and P2 = CD - the
      *> tail of the literal silently dropped.  The GROUP-USAGE clause is COBOL-2002 (group-usage-clause-2002),
      *> which is why 85 is not in the reject-at band: there the entry is refused for the clause itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GD GROUP-USAGE NATIONAL VALUE N"ABCDEF".
          05 P1 PIC N(2).
          05 P2 PIC N(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY P1
           STOP RUN.
*>--- test
*> id: pb4610-value-oversize-national-edited
*> rules: [SR-13.18.63.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR5 sentence 2: "National literals in the VALUE clause of an elementary item shall not
      *> exceed the size indicated by an explicit PICTURE clause."  A numeric-edited item of usage NATIONAL is
      *> of class national (8.5.2.1 Table 2), so SR7 admits a national literal for it and this sentence measures
      *> that literal against the EDITED picture: ZZ9 is three national positions and N"ABCDEF" is six.  The
      *> compiler measured only the alphanumeric twin (SR4, pb4610-value-oversize-numeric-edited); this program
      *> compiled clean at every edition and DISPLAY showed [ABC], the literal silently truncated
      *> (kb/Work PB4610, branch review round 1).  National items need 2002, so it is refused from 2002 on.
      *> The conforming boundary is pinned by pb4610_value_size_national_edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4610N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE PIC ZZ9 USAGE NATIONAL VALUE N"ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY NE
           STOP RUN.
*>--- test
*> id: pb4678-typedef-unused-value-oversize-national
*> rules: [SR-13.18.63.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR5 sentence 2: "National literals in the VALUE clause of an elementary item shall not
      *> exceed the size indicated by an explicit PICTURE clause."  13.18.58.4 GR1 makes the entry a type
      *> declaration whose clauses are source like any other; a type declaration allocates no storage (GR2), but
      *> its VALUE clause is still a VALUE clause of an elementary item.  ZZ9 is three national positions and
      *> N"ABCDEF" is six.  No item is described with TYPE NT, so the rule is a property of the declaration and the
      *> compiler has to answer it THERE: it used to answer only at a TYPE user, and compiled this program clean
      *> (kb/Work PB4678).  The conforming boundary is pinned by pb4678_typedef_value_national_edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4678N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NT TYPEDEF PIC ZZ9 USAGE NATIONAL VALUE N"ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb206-group-value-national-literal
*> rules: [SR-13.18.63.3-5, SR-13.18.63.3-13]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR13, sentence 1: a group-level VALUE's "literal-1 shall be of the same category as the
      *> group item or shall be a figurative constant that is permitted in a MOVE statement to a receiving item
      *> of that category."  GE is an alphanumeric group item (13.18.29.4 GR3; 8.5.2.1 - "class and category
      *> alphanumeric") and N"AB" is a NATIONAL literal (8.3.3.5), a different category, and not a figurative
      *> constant.  SR4's first sentence agrees for the same subject - an alphanumeric item's VALUE literals
      *> "shall be alphanumeric literals".
      *> MEASURED BEFORE THIS SCREEN (kb/Work PB206, on c86e0bf1): compiled CLEAN, E2 = AB - the national
      *> literal's characters deposited into an alphanumeric area with no conversion and no diagnostic, which
      *> is exactly the crossing 14.9.25.3 Table 16 refuses in a MOVE ("national" row, "alphanumeric" column).
      *> The whole category axis was unscreened for group subjects: DataBinder's elementary funnel is guarded
      *> `pic is not null` and a group has no PICTURE, so no group VALUE ever reached it.
      *> National literals are COBOL-2002 (national-data-2002), hence the reject-at band.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GE VALUE N"AB".
          05 E2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY E2
           STOP RUN.
*>--- test
*> id: pb3566-numeric-edited-value-zero-below-2023
*> rules: [SR-13.18.63.3-6]
*> portable: unverified
*>---
*> kb/Work PB3566 - the literal ZERO IS A NUMERIC LITERAL, so below COBOL-2023 it may not seed a numeric-edited item.
*> ISO 1989:2023 13.18.63.3 SR6 - "If the item is of category numeric-edited, then, subject to Syntax rules 2 and 3,
*> literals in formats 1, 2, and 4 of the VALUE clause may be numeric when they shall be converted to their
*> numeric-edited forms according to the rules for the MOVE statement" - is dated by Annex E.3.3 item 43 ("It is now
*> permitted to allow numeric-edited data items to be assigned values specified as numeric literals"), a COBOL-2023
*> addition with no exception for zero. SR6's last sentence ("the integer and decimal forms of the literal zero may
*> also be specified for either format") separates the fixed-point from the floating-point formats INSIDE that
*> permission; it is no all-edition exemption, and the only zero a numeric-edited item had before 2023 was the
*> FIGURATIVE constant ZERO (Annex E.2 item 28), which stays legal (pb3566_numeric_edited_value_zero_figurative).
*> Both literal spellings below shall be refused at 85, 2002 and 2014 (COBOL0900); the positive is
*> pb3566_numeric_edited_value_zero_2023.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3566NEZ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E0 PIC ZZ9.99 VALUE 0.
01 E5 PIC ZZ9.99 VALUE 0.0.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "E0 [" E0 "] E5 [" E5 "]"
    STOP RUN.
*>--- test
*> id: pb3566_numeric_edited_value_zero_2023
*> rules: [SR-13.18.63.3-6]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB3566 - at the edition that introduced it, a numeric literal ZERO seeds a numeric-edited item.
*> ISO 1989:2023 13.18.63.3 SR6 - "literals in formats 1, 2, and 4 of the VALUE clause may be numeric when they shall
*> be converted to their numeric-edited forms according to the rules for the MOVE statement" (Annex E.3.3 item 43:
*> a COBOL-2023 addition); the integer and decimal forms of the literal zero are numeric literals like any other.
*> The refusal below 2023 is pb3566-numeric-edited-value-zero-below-2023.
*>
*> EXPECTED VALUES, COMPUTED FROM THE RULES - never measured. Each zero is converted by the MOVE rules into its edited
*> form (13.18.40.5 editing rule 7 a): the replacement character, a space for 'Z', stands in "any character position
*> immediately preceding ... the first nonzero numeric character", and a '9' position always prints):
*>   ZI  PIC ZZ9.99          VALUE 0    -> [  0.00]   (ZZ suppressed, 9 prints '0', fraction 00)
*>   ZD  PIC ZZ9.99          VALUE 0.0  -> [  0.00]   (the decimal spelling of zero is the same numeric zero)
*>   ZC  PIC $ZZ9.99         VALUE 0    -> [$  0.00]  (fixed '$' insertion precedes the edited digits)
*>   ZB  PIC ZZ9.99 BLANK WHEN ZERO VALUE 0.0 -> [      ]  (13.18.63.3 SR8 NOTE 2 - BLANK WHEN ZERO "does effect
*>   initialization" for a numeric literal - and 13.18.8.4 GR1: the zero blanks the item)
*>   88 ZI-ZERO VALUE 0 on ZI: ZI holds zero, so the condition is true.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3566NEZ2023.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ZI PIC ZZ9.99 VALUE 0.
   88 ZI-ZERO VALUE 0.
01 ZD PIC ZZ9.99 VALUE 0.0.
01 ZC PIC $ZZ9.99 VALUE 0.
01 ZB PIC ZZ9.99 BLANK WHEN ZERO VALUE 0.0.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ZI=[" ZI "]"
    DISPLAY "ZD=[" ZD "]"
    DISPLAY "ZC=[" ZC "]"
    DISPLAY "ZB=[" ZB "]"
    IF ZI-ZERO
        DISPLAY "ZI-ZERO TRUE"
    ELSE
        DISPLAY "ZI-ZERO FALSE"
    END-IF
    GOBACK.
END PROGRAM PB3566NEZ2023.
*>--- test
*> id: pb6261-redefines-numeric-edited-value-below-2023
*> rules: [SR-13.18.63.3-6]
*> portable: unverified
*>---
*> kb/Work PB6261 - below COBOL-2023 a NUMERIC literal may not seed a numeric-edited item, REDEFINES or not.
*> ISO 1989:2023 13.18.63.3 SR6 (cite.py OK) - "literals in formats 1, 2, and 4 of the VALUE clause may be numeric when
*> they shall be converted to their numeric-edited forms according to the rules for the MOVE statement" is dated by
*> Annex E.3.3 item 43, a COBOL-2023 addition. The alias must not hide the refusal: the item NE below is described in a
*> group a REDEFINES aliases, so the compiler seeds it through the character-image lane. Shall be refused at 85, 2002
*> and 2014 (COBOL0900); the positive is pb6261_redefines_numeric_edited_value_seed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6261REDEFNEB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 NE PIC ZZ9.99 VALUE 1.5.
01 R REDEFINES G PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "NE [" NE "] R [" R "]"
    STOP RUN.
*>--- test
*> id: pb6261_redefines_numeric_edited_value_seed
*> rules: [SR-13.18.63.3-6]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB6261 - a numeric-edited item's VALUE is the same edited image whether or not an alias (a REDEFINES) exists.
*> ISO 1989:2023 13.18.63.3 SR6 (cite.py OK) - "If the item is of category numeric-edited, then, subject to Syntax rules 2
*> and 3, literals in formats 1, 2, and 4 of the VALUE clause may be numeric when they shall be converted to their
*> numeric-edited forms according to the rules for the MOVE statement ... though the figurative constant ZERO or ZEROES
*> and the integer and decimal forms of the literal zero may also be specified for either format and shall be treated
*> identically as the literal zero" - the figurative ZERO and the numeric literals are converted by the MOVE rules
*> (a COBOL-2023 addition, Annex E.3.3 item 43). The group G below is redefined by R, so the compiler seeds G through
*> the character-image lane; that lane used to compose a numeric-edited VALUE with a second copy of the rule and read
*> ZERO as the zero-fill "000000" where the plain item reads the edited zero.
*> The refusal below 2023 is pb6261-redefines-numeric-edited-value-below-2023.
*>
*> EXPECTED VALUES, COMPUTED FROM THE RULES - never measured. Each value is converted by the MOVE rules into its edited
*> form (13.18.40.5 editing rule 7 a): the replacement character, a space for 'Z', stands in "any character position
*> immediately preceding ... the first nonzero numeric character", a '9' position always prints:
*>   ZI  PIC ZZ9.99          VALUE ZERO      -> [  0.00]
*>   ZN  PIC ZZ9.99          VALUE 0         -> [  0.00]   (the literal zero, treated identically)
*>   ZB  PIC ZZ9.99 BLANK WHEN ZERO VALUE ZERO -> [      ] (SR8 NOTE 2 - BLANK WHEN ZERO does effect initialization)
*>   ZC  PIC $ZZ9.99         VALUE ZERO      -> [$  0.00]  (the fixed '$' insertion precedes the edited digits)
*>   ZF  PIC ZZ9.99          VALUE 1.5       -> [  1.50]
*>   FE  PIC +9.99E+99       VALUE 1.5E+2    -> [+1.50E+02] (floating-point literal into a floating-point edited item;
*>                                                 150 = 1.50 x 10^2, the '+' prints for a nonnegative value)
*>   R   PIC X(40) is the concatenation of those six images, byte for byte (13.18.44.4 GR1, the storage association).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6261REDEFNE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 ZI PIC ZZ9.99 VALUE ZERO.
   05 ZN PIC ZZ9.99 VALUE 0.
   05 ZB PIC ZZ9.99 BLANK WHEN ZERO VALUE ZERO.
   05 ZC PIC $ZZ9.99 VALUE ZERO.
   05 ZF PIC ZZ9.99 VALUE 1.5.
   05 FE PIC +9.99E+99 VALUE 1.5E+2.
01 R REDEFINES G PIC X(40).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ZI=[" ZI "]"
    DISPLAY "ZN=[" ZN "]"
    DISPLAY "ZB=[" ZB "]"
    DISPLAY "ZC=[" ZC "]"
    DISPLAY "ZF=[" ZF "]"
    DISPLAY "FE=[" FE "]"
    DISPLAY "R=[" R "]"
    GOBACK.
END PROGRAM PB6261REDEFNE.
