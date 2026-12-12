*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb492_national_edited_2023
*> rules: [GR-13.18.40.4-1, GR-13.18.40.4-2, GR-13.18.40.4-10, GR-13.18.40.5-2, GR-13.18.40.5-3, SR-13.18.60.3-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB492 - CATEGORY NATIONAL-EDITED (ISO 1989:2023 8.5.2.11, 13.18.40.4 GR10).
      *>
      *> 13.18.40.4 GR10: "To define an item as national-edited, character-string-1 shall include
      *> - at least one symbol 'N', and - at least one instance of character-1 or one of the symbols
      *> from the set 'B', '0', '/'." 13.18.40.5 rule 2's Table 7 gives the category exactly ONE type
      *> of editing, "| National-edited | Simple insertion |", and rule 3 says what that does: "Simple
      *> insertion editing results in the insertion character occupying the same character position in
      *> the edited item as the associated symbol occupies in character-string-1." GR1 makes every
      *> symbol representing a character position a NATIONAL character position ("When the usage of the
      *> subject of the entry is national, each symbol representing a character position defines a
      *> national character position"), and GR2 puts the insertion characters in the national form
      *> ("When the usage of the item being edited is national, the value is the national character
      *> representation").
      *>
      *> EVERY expected byte below is computed from GR14's per-symbol text plus rule 3, position by
      *> position - never read off a run:
      *>   N  "Each symbol 'N' represents a national character position that shall contain a character
      *>      from the computer's national character set" - a DATA position, filled from the sending
      *>      operand left to right (14.9.25.4 GR6 a: "alignment and any necessary space filling shall
      *>      take place as defined in 14.6.8").
      *>   B  "Each symbol 'B' represents a character position into which the character space will be
      *>      inserted during editing."
      *>   0  "Each symbol '0' (zero) represents a character position into which the character zero
      *>      will be inserted during editing."
      *>   /  "Each symbol '/' (slant) represents a character position into which the character slant
      *>      will be inserted during editing."
      *> and each of the four "is counted in the size of the item", so NNBNN is FIVE positions and
      *> N(2)B0/N(2) is SEVEN.
      *>
      *>   NEB   NNBNN       <- N"ABCD"  => A B [space] C D              = "AB CD"
      *>   NE0   NN0NN       <- N"ABCD"  => A B [zero]  C D              = "AB0CD"
      *>   NESL  N/N         <- N"AB"    => A [slant] B                  = "A/B"
      *>   NEMIX N(2)B0/N(2) <- N"ABCD"  => A B [space][zero][slant] C D = "AB 0/CD"
      *>   NESH  NNBNN       <- N"AB"    => the sending operand is exhausted after the two leading
      *>         data positions, so 14.6.8 space-fills the remaining ones and the 'B' still inserts
      *>         its space at position 3                                = "AB   "
      *>
      *> Editing applies to EVERY valid elementary move into the item, not only to a literal source:
      *> 14.9.25.4 GR6 - "Any necessary conversion of data from one form of internal representation to
      *> another takes place during valid elementary moves, along with any editing specified for, or
      *> de-editing implied by, the receiving data item." MOVE national -> national-edited is
      *> 14.9.25.3 Table 16's National row against the "National, National-edited" column = Yes.
      *>
      *> INITIALIZE: 14.9.20.4 GR4 - "Otherwise, the implicit statement is: MOVE sending-operand TO
      *> receiving-operand" - and GR6 c)'s table gives receiving operand national-edited the sending
      *> operand "| National-edited | Figurative constant national SPACES |". Because that implicit
      *> statement is a MOVE, GR6's editing applies to it too: the DATA positions take national spaces
      *> and each INSERTION position still takes its own character. NNBNN becomes five spaces (the
      *> 'B' inserts a space where the data would also have been a space), while NN0NN becomes
      *> "  0  " - the zero survives, which is exactly what separates editing from a plain fill.
      *>
      *> VALUE: 13.18.63.3 SR5 - "If the item is of category national or national-edited, literals in
      *> the VALUE clause shall be national literals" - and SR11 - "Editing characters in a picture
      *> character-string for an alphanumeric-edited or national-edited data item do not cause editing of
      *> the initial value when the data item is initialized", with NOTE 3: "The programmer is responsible
      *> for specifying the value of a literal associated with an alphanumeric-edited or national-edited
      *> item in edited form." So VALUE N"AB CD" is stored EXACTLY as written - the 'B' does NOT re-insert
      *> and the data positions are not re-packed - and the image is "AB CD". An ALPHANUMERIC literal
      *> there is SR5's other half and is refused:
      *> conformance:cases/13.18.63-VALUE/pb492-national-edited-value-literal-class (COBOL0898).
      *>
      *> COMPARISON: 8.5.2.1 Table 2 puts category national-edited in class NATIONAL
      *> ("| National | National<br>National-edited<br>Numeric-edited (if usage is national) |"), so
      *> the edited image compares against a national literal with no conversion.
      *>
      *> National-edited data is a COBOL-2002 introduction; the 85 rejection is
      *> conformance:cases/13.18.40-PICTURE/pb492-national-edited-at-85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB492NE3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEB      PIC NNBNN.
       01 NE0      PIC NN0NN.
       01 NESL     PIC N/N.
       01 NEMIX    PIC N(2)B0/N(2).
       01 NESH     PIC NNBNN.
       01 N-SRC    PIC N(4) VALUE N"ABCD".
       01 NEV      PIC NNBNN VALUE N"AB CD".
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"ABCD" TO NEB
           MOVE N"ABCD" TO NE0
           MOVE N"AB" TO NESL
           MOVE N"ABCD" TO NEMIX
           MOVE N"AB" TO NESH
           DISPLAY "NEB=[" NEB "]"
           DISPLAY "NE0=[" NE0 "]"
           DISPLAY "NESL=[" NESL "]"
           DISPLAY "NEMIX=[" NEMIX "]"
           DISPLAY "NESH=[" NESH "]"
      *> Field-to-field: a category-national sending ITEM into a national-edited receiver.
           MOVE N-SRC TO NEB
           DISPLAY "FLD=[" NEB "]"
      *> INITIALIZE - national SPACES into the data positions; the insertion positions keep their own
      *> characters, so NE0 still shows its zero.
           INITIALIZE NEB
           INITIALIZE NE0
           DISPLAY "INITB=[" NEB "]"
           DISPLAY "INIT0=[" NE0 "]"
      *> Class national (8.5.2.1 Table 2) - the edited image compares against a national literal.
           MOVE N"ABCD" TO NEB
           DISPLAY "VAL=[" NEV "]"
           IF NEB = N"AB CD" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO"
           GOBACK.
END PROGRAM PB492NE3.
*>--- test
*> id: pb646_national_form_numeric_2023
*> rules: [GR-13.18.40.4-1, GR-13.18.40.4-2, GR-13.18.40.4-8, SR-13.18.60.3-12, SR-13.18.63.3-7, SR-13.18.63.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB646 - the NATIONAL-FORM data of ISO 1989:2023 13.18.60.3 SR12: a numeric, a
      *> numeric-edited and a boolean PICTURE under USAGE NATIONAL.
      *>
      *> 13.18.60.3 SR12: "An elementary data item with usage national shall be described with a
      *> picture character-string that describes a boolean, national, national-edited, numeric, or
      *> numeric-edited data item." FIVE shapes; the first two of them (national, national-edited) were
      *> already live and the other three were refused BY NAME at COBOL0899 until this landing.
      *>
      *> WHAT USAGE NATIONAL CHANGES, AND WHAT IT DOES NOT.
      *>   13.18.40.4 GR1: "When the usage of the subject of the entry is national, each symbol
      *>     representing a character position defines a national character position." So the item's
      *>     digits, its separate sign and its insertion characters are NATIONAL character positions -
      *>     the same characters its DISPLAY twin holds, in a different character set.
      *>   13.18.60.4 GR8: "National characters shall be represented in the storage of the computer as
      *>     characters of a uniform size equal to or a multiple of the size of characters in the
      *>     computer's alphanumeric character set." The implementor pins that size; WiseOwl COBOL pins TWO
      *>     bytes, UTF-16BE (data-model design D-N1), so an n-position item occupies 2n bytes.
      *> Nothing else moves: the VALUE is the same number, the arithmetic is the same arithmetic, and
      *> the character image is the same digit run (design D-N7).
      *>
      *> EVERY expected line below is computed from the standard, not read off a run:
      *>
      *> NNUM  PIC 9(3) USAGE NATIONAL VALUE 123 -> three '9' digit positions (GR14: "Each symbol '9'
      *>       represents a digit position that contains a numeral and is counted in the size of the
      *>       item"), so [123]; after ADD 1, [124]. FUNCTION LENGTH is 15.50.4 r2 - "an elementary
      *>       data item of usage national other than a boolean data item ... the length of argument-1
      *>       in national character positions" - so 3; FUNCTION BYTE-LENGTH is GR8's size, 2 x 3 = 6.
      *>
      *> NSGN  PIC S9(3) USAGE NATIONAL SIGN IS LEADING SEPARATE VALUE -45. 13.18.52.3 SR2 admits the
      *>       SIGN clause here by name ("The usage of an elementary item for which the SIGN clause is
      *>       specified shall be display or national") and GR6a makes the separate sign "the leading
      *>       (or, respectively, trailing) character position of the data item to which it applies;
      *>       this character position is not a digit position", with GR6b's operational signs '+' and
      *>       '-'. So the item is FOUR national character positions - [-045] - LENGTH 4 and
      *>       BYTE-LENGTH 8. (Its DISPLAY twin answers 4 for LENGTH too; the two spellings differ only
      *>       in GR8's per-character size.)
      *>
      *> GSE / SAMES  13.18.49.4 GR5: "If an alphanumeric group item, national group item, or
      *>       strongly-typed group item to which data-name-1 is subordinate contains a SIGN clause,
      *>       the effect is as though that SIGN clause had been specified for the subject of the
      *>       entry." GR3 says the same for a USAGE clause and GR1 copies the rest of the
      *>       description ("the effect ... is as though the data description identified by
      *>       data-name-1 had been coded in place of the SAME AS clause, excluding the level-number,
      *>       name, and the CONSTANT RECORD, EXTERNAL, GLOBAL, REDEFINES, and SELECT WHEN clauses" -
      *>       the VALUE clause is not in that list, so it comes too). SAMES therefore IS GSE's
      *>       description: usage national, PIC S9(3), SIGN IS LEADING SEPARATE, VALUE -45 - and by
      *>       13.18.52.4 GR6a over 13.18.40.4 GR1 that is FOUR national character positions,
      *>       [-045], LENGTH 4, BYTE-LENGTH 8 - the same three answers GSE itself gives. The two
      *>       routes by which an item acquires an ancestor's SIGN clause must agree; while they did
      *>       not, this shape measured 3 / 6 / [04N] (the over-punch image of a DISPLAY item).
      *>
      *> NED   PIC ZZ9 USAGE NATIONAL VALUE N"  7". 8.5.2.1 Table 2 puts "Numeric-edited (if usage is
      *>       national)" in class NATIONAL, so 13.18.63.3 SR7 - "If the item is of category
      *>       numeric-edited and the literal is of class alphanumeric or national, the class of the
      *>       literal shall conform to that of the data item" - requires a NATIONAL literal here, and
      *>       SR11 does not edit it ("Editing characters ... are used in editing of the initial value
      *>       when the data item is initialized and the literal is numeric"), so it stores verbatim:
      *>       [  7]. After MOVE 42, GR14's Z ("represents a ... digit position ... leading zeroes are
      *>       replaced by the space character") suppresses the one leading zero of 042: [ 42].
      *>       MOVE NED TO D3 then DE-EDITS (14.9.25.4 GR5 - "De-editing takes place only when the
      *>       sending operand is a numeric-edited data item and the receiving item is a numeric or a
      *>       numeric-edited data item"): [042].
      *>
      *> NBOOL PIC 1(4) USAGE NATIONAL VALUE B"1010". 13.18.40.4 GR8 ("To define an item as boolean,
      *>       character-string-1 shall contain only one or more occurrences of the symbol '1'") makes
      *>       it category boolean, SR12 admits the usage, and 13.18.63.3 SR10 takes the boolean
      *>       literal: [1010]. FUNCTION LENGTH is 15.50.4 r1, "the length of argument-1 in boolean
      *>       positions" - 4 - while BYTE-LENGTH is GR8's size over those 4 national positions, 8.
      *>
      *> NBZ / NBZN  13.18.8.3 SR2 admits BLANK WHEN ZERO on a usage-NATIONAL item by name ("The
      *>       subject of the entry shall be implicitly or explicitly described as usage display or
      *>       usage national"). 13.18.63.3 SR8: "When a numeric-edited data description includes the
      *>       BLANK WHEN ZERO clause and the VALUE clause uses either an alphanumeric or national
      *>       literal, the BLANK WHEN ZERO clause has no effect on initialization" - so NBZ, seeded
      *>       from N"  0", keeps [  0]; NBZN, seeded from the NUMERIC literal 0, is blanked by SR8's
      *>       NOTE 2 and 13.18.8.4 GR1: [   ]. After MOVE 0 the clause applies to both: [   ] / [   ].
      *>
      *> GL    13.18.60.4 GR1 - "If the USAGE clause is specified or implied at a group level, it
      *>       applies only to each elementary item in the group" - so GL is the SAME item its written
      *>       spelling produces: [012].
      *>
      *> NGA / NGB  A GROUP-LEVEL VALUE over a NATIONAL GROUP, which is the one group shape whose
      *>       subordinate numeric items may be national at all. 13.18.29.3 SR3: "All elementary items
      *>       subordinate to the subject of the entry shall be explicitly or implicitly described as
      *>       usage national" - and the rule contemplates numeric ones by name ("Any signed numeric
      *>       data items shall be described with the SIGN IS SEPARATE clause"). 13.18.63.3 SR14's
      *>       usage-DISPLAY requirement is written about items "subordinate to an alphanumeric group
      *>       item" and so does not reach here; SR5 requires the group VALUE literal to be a NATIONAL
      *>       literal, and 13.18.63.4 GR5 - "If a VALUE clause is specified in a data description
      *>       entry of a group item, the group area is initialized without consideration for the
      *>       individual elementary or group items contained within this group" - deposits it
      *>       POSITIONALLY. 13.18.29.4 GR2b measures that area as "PICTURE N(m), where m is the
      *>       length of the group": NGA's 2 national positions + NGB's 3 = 5, so N"AB123" fills it
      *>       exactly and the members take positions 1-2 and 3-5: [AB] and [123]. That is the same
      *>       distribution the ALPHANUMERIC twin AGA/AGB gets from "AB123" - the national form
      *>       differs only in 13.18.60.4 GR8's per-character size (design D-N7), never in which
      *>       characters land where.
      *>
      *> NNUM(2:2)  8.4.3.3.4 GR3: "If the data item referenced by identifier-1 is explicitly or
      *>       implicitly described as usage NATIONAL and its category is other than national, it is
      *>       operated upon for purposes of reference modification as if it were redefined as a data
      *>       item of class and category national of the same size", and GR6c makes the slice class
      *>       and category NATIONAL. Over [124] the slice is positions 2-3: [24]. Table 16's National
      *>       row then admits the national receiver.
      *>
      *> NUMERIC class condition: 8.8.4.4.4 - "If the usage of the data item referenced by identifier-1
      *>       is implicitly or explicitly display or national, the condition is true if the presence or
      *>       absence of an operational sign ... is in agreement with the data description ... and if
      *>       the content, except for the operational sign, consists entirely of the characters 0, 1,
      *>       2, 3, ..., 9" - true for both NNUM and NSGN.
      *>
      *> The BYTE image is pinned by conformance:cases/13.18.40-PICTURE/pb646_national_form_numeric_bytes (a REDEFINES
      *> over the same items) and the 85 rejection by
      *> conformance:cases/13.18.40-PICTURE/pb646-national-form-numeric-at-85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB646NF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NNUM  PIC 9(3) USAGE NATIONAL VALUE 123.
       01 NSGN  PIC S9(3) USAGE NATIONAL SIGN IS LEADING SEPARATE VALUE -45.
       01 NED   PIC ZZ9 USAGE NATIONAL VALUE N"  7".
       01 NBOOL PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 NBZ   PIC ZZ9 USAGE NATIONAL BLANK WHEN ZERO VALUE N"  0".
       01 NBZN  PIC ZZ9 USAGE NATIONAL BLANK WHEN ZERO VALUE 0.
       01 GRP   USAGE NATIONAL.
          05 GL PIC 9(3) VALUE 12.
       01 GSGN  USAGE NATIONAL SIGN IS LEADING SEPARATE.
          05 GSE PIC S9(3) VALUE -45.
       01 SAMES SAME AS GSE.
       01 NG GROUP-USAGE NATIONAL VALUE N"AB123".
          05 NGA PIC N(2).
          05 NGB PIC 9(3).
       01 AG VALUE "AB123".
          05 AGA PIC X(2).
          05 AGB PIC 9(3).
       01 D3    PIC 9(3) VALUE 0.
       01 NW    PIC N(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "NNUM=[" NNUM "]"
           DISPLAY "NSGN=[" NSGN "]"
           DISPLAY "NED=[" NED "]"
           DISPLAY "NBOOL=[" NBOOL "]"
           DISPLAY "NBZ=[" NBZ "]"
           DISPLAY "NBZN=[" NBZN "]"
           DISPLAY "GL=[" GL "]"
      *> 13.18.49.4 GR1/GR3/GR5 - the SAME AS subject is the target's whole description, ancestor
      *> USAGE and SIGN clauses included.
           DISPLAY "GSE=[" GSE "]"
           DISPLAY "SAMES=[" SAMES "]"
           DISPLAY "SLEN=" FUNCTION LENGTH(SAMES) " "
               FUNCTION BYTE-LENGTH(SAMES)
      *> 13.18.63.4 GR5 over a national group - the positional deposit, against its alphanumeric twin.
           DISPLAY "NG=[" NGA "][" NGB "]"
           DISPLAY "AG=[" AGA "][" AGB "]"
      *> The value is the number, not the characters: arithmetic is the DISPLAY twin's arithmetic.
           ADD 1 TO NNUM
           DISPLAY "ADD=[" NNUM "]"
           MOVE 42 TO NED
           DISPLAY "EDIT=[" NED "]"
           MOVE NED TO D3
           DISPLAY "DEEDIT=[" D3 "]"
      *> 13.18.8.4 GR1 - a zero STORED into either blank-when-zero item blanks it.
           MOVE 0 TO NBZ
           MOVE 0 TO NBZN
           DISPLAY "BZ0=[" NBZ "][" NBZN "]"
      *> 15.50.4 r1 / r2 and 13.18.60.4 GR8.
           DISPLAY "LEN=" FUNCTION LENGTH(NNUM) " " FUNCTION LENGTH(NSGN)
               " " FUNCTION LENGTH(NBOOL)
           DISPLAY "BYTES=" FUNCTION BYTE-LENGTH(NNUM) " "
               FUNCTION BYTE-LENGTH(NSGN) " " FUNCTION BYTE-LENGTH(NBOOL)
      *> 8.8.4.4.4 - the NUMERIC class condition over a usage-national numeric item.
           IF NNUM IS NUMERIC THEN DISPLAY "NUM1=YES" ELSE DISPLAY "NUM1=NO"
           END-IF
           IF NSGN IS NUMERIC THEN DISPLAY "NUM2=YES" ELSE DISPLAY "NUM2=NO"
           END-IF
      *> 8.4.3.3.4 GR3/GR6c - the slice is class and category national.
           MOVE NNUM(2:2) TO NW
           DISPLAY "REFMOD=[" NW "]"
           GOBACK.
END PROGRAM PB646NF3.
*>--- test
*> id: pb646_national_form_numeric_bytes
*> rules: [GR-13.18.40.4-1, GR-13.18.40.4-2, SR-13.18.60.3-12, DOC-A.1-213]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB646 - the BYTE IMAGE of national-form numeric data (ISO 1989:2023 13.18.60.4 GR8).
      *>
      *> GR8: "National characters shall be represented in the storage of the computer as characters of
      *> a uniform size equal to or a multiple of the size of characters in the computer's alphanumeric
      *> character set. Each implementor shall specify the size and representation of characters stored
      *> for usage NATIONAL." WiseOwl COBOL pins TWO bytes per national character position, UTF-16 big-endian
      *> (data-model design D-N1); this golden is where that determination is OBSERVED rather than
      *> asserted, through the byte surfaces 13.18.44 REDEFINES and 14.9.3 the record area.
      *>
      *> 13.18.40.4 GR1 makes each symbol of a usage-national PICTURE a NATIONAL character position, so
      *>   NB1 PIC 9(3) USAGE NATIONAL is 3 positions = 6 bytes
      *>   NB2 PIC 9(2) USAGE NATIONAL is 2 positions = 4 bytes
      *> and the group is 10 bytes, which FUNCTION BYTE-LENGTH (15.14.4) reports and over which
      *> 13.18.44.4 GR1 lays the redefining PIC X(10).
      *>
      *> The redefining item's ten alphanumeric positions hold, in order, the UTF-16BE serialization of
      *> "123" and "45": 00 31 00 32 00 33 00 34 00 35. Reading it back through an ordinary alphanumeric
      *> REDEFINES would print those NUL bytes, so the golden measures the ODD positions instead - the
      *> low byte of each pair - which are exactly the digit characters. The EVEN positions are each the
      *> high byte 00, and the golden asserts that too: it is the half of the determination a
      *> single-byte reading would not distinguish.
      *>
      *> WRITING THROUGH THE OTHER DESCRIPTION IS THE SAME AREA (13.18.44.4 GR1 - "the storage area ...
      *> begins at the first bit of the data item referenced by data-name-2 and continues over an area
      *> sufficient to contain the number of bits required"): storing the ten characters of the
      *> serialization of 987 / 65 through RB makes NB1 read 987 and NB2 read 65.
      *>
      *> THE INSERTION CHARACTERS OF A NATIONAL-FORM NUMERIC-EDITED ITEM (13.18.40.4 GR2): "The value of
      *> insertion and replacement characters in a resultant edited item is the value of those characters
      *> in the computer's runtime coded character set. When the usage of the item being edited is
      *> national, the value is the national character representation; otherwise, the value is the
      *> alphanumeric character representation." NEDIT PIC ZZ9.99 USAGE NATIONAL is SIX national
      *> character positions (GR1 + GR14's Z / 9 / '.'), so 12 bytes, and after MOVE 42.5 its image is
      *> " 42.50" - where the '.' is an INSERTION position (GR14: "the character '.' represents the
      *> decimal point for alignment purposes and ... represents a character position into which the
      *> character '.' is inserted"). The golden reads the 6 LOW bytes back as the image and counts the
      *> 6 HIGH bytes as zero, which is what "the national character representation" of a period is under
      *> the D-N4 total UTF-16 identity: U+002E, serialized 00 2E - not one byte, and not a national
      *> character that differs from its alphanumeric correspondent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB646NB3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NGRP.
          05 NB1 PIC 9(3) USAGE NATIONAL VALUE 123.
          05 NB2 PIC 9(2) USAGE NATIONAL VALUE 45.
       01 RB REDEFINES NGRP PIC X(10).
       01 EGRP.
          05 NEDIT PIC ZZ9.99 USAGE NATIONAL.
       01 RE REDEFINES EGRP PIC X(12).
       01 LOWS PIC X(5).
       01 ELOW PIC X(6).
       01 HIGHZ PIC 9 VALUE 0.
       01 I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BYTES=" FUNCTION BYTE-LENGTH(NGRP)
           MOVE SPACE TO LOWS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE RB(2 * I:1) TO LOWS(I:1)
           END-PERFORM
           DISPLAY "LOW=[" LOWS "]"
           MOVE 0 TO HIGHZ
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF RB(2 * I - 1:1) = LOW-VALUE THEN ADD 1 TO HIGHZ END-IF
           END-PERFORM
           DISPLAY "HIGHZEROS=" HIGHZ
      *> Write the other description of the same area and read the national items back.
           MOVE LOW-VALUE TO RB(1:1)
           MOVE "9" TO RB(2:1)
           MOVE LOW-VALUE TO RB(3:1)
           MOVE "8" TO RB(4:1)
           MOVE LOW-VALUE TO RB(5:1)
           MOVE "7" TO RB(6:1)
           MOVE LOW-VALUE TO RB(7:1)
           MOVE "6" TO RB(8:1)
           MOVE LOW-VALUE TO RB(9:1)
           MOVE "5" TO RB(10:1)
           DISPLAY "NB1=[" NB1 "] NB2=[" NB2 "]"
      *> 13.18.40.4 GR1/GR2/GR14 over a national-form NUMERIC-EDITED item.
           MOVE 42.5 TO NEDIT
           DISPLAY "EDIT=[" NEDIT "]"
           DISPLAY "EBYTES=" FUNCTION BYTE-LENGTH(EGRP)
           MOVE SPACE TO ELOW
           MOVE 0 TO HIGHZ
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE RE(2 * I:1) TO ELOW(I:1)
               IF RE(2 * I - 1:1) = LOW-VALUE THEN ADD 1 TO HIGHZ END-IF
           END-PERFORM
           DISPLAY "ELOW=[" ELOW "]"
           DISPLAY "EHIGHZEROS=" HIGHZ
           GOBACK.
END PROGRAM PB646NB3.
*>--- test
*> id: pb646_national_form_numeric_2014
*> rules: [GR-13.18.40.4-1, GR-13.18.40.4-8, SR-13.18.60.3-12, SR-13.18.63.3-8]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB646 - the NATIONAL-FORM data of ISO 1989:2023 13.18.60.3 SR12: a numeric, a
      *> numeric-edited and a boolean PICTURE under USAGE NATIONAL.
      *>
      *> 13.18.60.3 SR12: "An elementary data item with usage national shall be described with a
      *> picture character-string that describes a boolean, national, national-edited, numeric, or
      *> numeric-edited data item." FIVE shapes; the first two of them (national, national-edited) were
      *> already live and the other three were refused BY NAME at COBOL0899 until this landing.
      *>
      *> WHAT USAGE NATIONAL CHANGES, AND WHAT IT DOES NOT.
      *>   13.18.40.4 GR1: "When the usage of the subject of the entry is national, each symbol
      *>     representing a character position defines a national character position." So the item's
      *>     digits, its separate sign and its insertion characters are NATIONAL character positions -
      *>     the same characters its DISPLAY twin holds, in a different character set.
      *>   13.18.60.4 GR8: "National characters shall be represented in the storage of the computer as
      *>     characters of a uniform size equal to or a multiple of the size of characters in the
      *>     computer's alphanumeric character set." The implementor pins that size; WiseOwl COBOL pins TWO
      *>     bytes, UTF-16BE (data-model design D-N1), so an n-position item occupies 2n bytes.
      *> Nothing else moves: the VALUE is the same number, the arithmetic is the same arithmetic, and
      *> the character image is the same digit run (design D-N7).
      *>
      *> EVERY expected line below is computed from the standard, not read off a run:
      *>
      *> NNUM  PIC 9(3) USAGE NATIONAL VALUE 123 -> three '9' digit positions (GR14: "Each symbol '9'
      *>       represents a digit position that contains a numeral and is counted in the size of the
      *>       item"), so [123]; after ADD 1, [124]. FUNCTION LENGTH is 15.50.4 r2 - "an elementary
      *>       data item of usage national other than a boolean data item ... the length of argument-1
      *>       in national character positions" - so 3; FUNCTION BYTE-LENGTH is GR8's size, 2 x 3 = 6.
      *>
      *> NSGN  PIC S9(3) USAGE NATIONAL SIGN IS LEADING SEPARATE VALUE -45. 13.18.52.3 SR2 admits the
      *>       SIGN clause here by name ("The usage of an elementary item for which the SIGN clause is
      *>       specified shall be display or national") and GR6a makes the separate sign "the leading
      *>       (or, respectively, trailing) character position of the data item to which it applies;
      *>       this character position is not a digit position", with GR6b's operational signs '+' and
      *>       '-'. So the item is FOUR national character positions - [-045] - LENGTH 4 and
      *>       BYTE-LENGTH 8. (Its DISPLAY twin answers 4 for LENGTH too; the two spellings differ only
      *>       in GR8's per-character size.)
      *>
      *> GSE / SAMES  13.18.49.4 GR5: "If an alphanumeric group item, national group item, or
      *>       strongly-typed group item to which data-name-1 is subordinate contains a SIGN clause,
      *>       the effect is as though that SIGN clause had been specified for the subject of the
      *>       entry." GR3 says the same for a USAGE clause and GR1 copies the rest of the
      *>       description ("the effect ... is as though the data description identified by
      *>       data-name-1 had been coded in place of the SAME AS clause, excluding the level-number,
      *>       name, and the CONSTANT RECORD, EXTERNAL, GLOBAL, REDEFINES, and SELECT WHEN clauses" -
      *>       the VALUE clause is not in that list, so it comes too). SAMES therefore IS GSE's
      *>       description: usage national, PIC S9(3), SIGN IS LEADING SEPARATE, VALUE -45 - and by
      *>       13.18.52.4 GR6a over 13.18.40.4 GR1 that is FOUR national character positions,
      *>       [-045], LENGTH 4, BYTE-LENGTH 8 - the same three answers GSE itself gives. The two
      *>       routes by which an item acquires an ancestor's SIGN clause must agree; while they did
      *>       not, this shape measured 3 / 6 / [04N] (the over-punch image of a DISPLAY item).
      *>
      *> NED   PIC ZZ9 USAGE NATIONAL VALUE N"  7". 8.5.2.1 Table 2 puts "Numeric-edited (if usage is
      *>       national)" in class NATIONAL, so 13.18.63.3 SR7 - "If the item is of category
      *>       numeric-edited and the literal is of class alphanumeric or national, the class of the
      *>       literal shall conform to that of the data item" - requires a NATIONAL literal here, and
      *>       SR11 does not edit it ("Editing characters ... are used in editing of the initial value
      *>       when the data item is initialized and the literal is numeric"), so it stores verbatim:
      *>       [  7]. After MOVE 42, GR14's Z ("represents a ... digit position ... leading zeroes are
      *>       replaced by the space character") suppresses the one leading zero of 042: [ 42].
      *>       MOVE NED TO D3 then DE-EDITS (14.9.25.4 GR5 - "De-editing takes place only when the
      *>       sending operand is a numeric-edited data item and the receiving item is a numeric or a
      *>       numeric-edited data item"): [042].
      *>
      *> NBOOL PIC 1(4) USAGE NATIONAL VALUE B"1010". 13.18.40.4 GR8 ("To define an item as boolean,
      *>       character-string-1 shall contain only one or more occurrences of the symbol '1'") makes
      *>       it category boolean, SR12 admits the usage, and 13.18.63.3 SR10 takes the boolean
      *>       literal: [1010]. FUNCTION LENGTH is 15.50.4 r1, "the length of argument-1 in boolean
      *>       positions" - 4 - while BYTE-LENGTH is GR8's size over those 4 national positions, 8.
      *>
      *> NBZ / NBZN  13.18.8.3 SR2 admits BLANK WHEN ZERO on a usage-NATIONAL item by name ("The
      *>       subject of the entry shall be implicitly or explicitly described as usage display or
      *>       usage national"). 13.18.63.3 SR8: "When a numeric-edited data description includes the
      *>       BLANK WHEN ZERO clause and the VALUE clause uses either an alphanumeric or national
      *>       literal, the BLANK WHEN ZERO clause has no effect on initialization" - so NBZ, seeded
      *>       from N"  0", keeps [  0]; NBZN, STORED from the NUMERIC literal 0 by a MOVE (a numeric literal VALUE on a
      *>       numeric-edited item is a COBOL-2023 permission, Annex E.3.3 item 43), is blanked by
      *>       13.18.8.4 GR1 alone (a receiving operand set to zero; no VALUE clause is involved): [   ]. After MOVE 0 the clause applies to both: [   ] / [   ].
      *>
      *> GL    13.18.60.4 GR1 - "If the USAGE clause is specified or implied at a group level, it
      *>       applies only to each elementary item in the group" - so GL is the SAME item its written
      *>       spelling produces: [012].
      *>
      *> NGA / NGB  A GROUP-LEVEL VALUE over a NATIONAL GROUP, which is the one group shape whose
      *>       subordinate numeric items may be national at all. 13.18.29.3 SR3: "All elementary items
      *>       subordinate to the subject of the entry shall be explicitly or implicitly described as
      *>       usage national" - and the rule contemplates numeric ones by name ("Any signed numeric
      *>       data items shall be described with the SIGN IS SEPARATE clause"). 13.18.63.3 SR14's
      *>       usage-DISPLAY requirement is written about items "subordinate to an alphanumeric group
      *>       item" and so does not reach here; SR5 requires the group VALUE literal to be a NATIONAL
      *>       literal, and 13.18.63.4 GR5 - "If a VALUE clause is specified in a data description
      *>       entry of a group item, the group area is initialized without consideration for the
      *>       individual elementary or group items contained within this group" - deposits it
      *>       POSITIONALLY. 13.18.29.4 GR2b measures that area as "PICTURE N(m), where m is the
      *>       length of the group": NGA's 2 national positions + NGB's 3 = 5, so N"AB123" fills it
      *>       exactly and the members take positions 1-2 and 3-5: [AB] and [123]. That is the same
      *>       distribution the ALPHANUMERIC twin AGA/AGB gets from "AB123" - the national form
      *>       differs only in 13.18.60.4 GR8's per-character size (design D-N7), never in which
      *>       characters land where.
      *>
      *> NNUM(2:2)  8.4.3.3.4 GR3: "If the data item referenced by identifier-1 is explicitly or
      *>       implicitly described as usage NATIONAL and its category is other than national, it is
      *>       operated upon for purposes of reference modification as if it were redefined as a data
      *>       item of class and category national of the same size", and GR6c makes the slice class
      *>       and category NATIONAL. Over [124] the slice is positions 2-3: [24]. Table 16's National
      *>       row then admits the national receiver.
      *>
      *> NUMERIC class condition: 8.8.4.4.4 - "If the usage of the data item referenced by identifier-1
      *>       is implicitly or explicitly display or national, the condition is true if the presence or
      *>       absence of an operational sign ... is in agreement with the data description ... and if
      *>       the content, except for the operational sign, consists entirely of the characters 0, 1,
      *>       2, 3, ..., 9" - true for both NNUM and NSGN.
      *>
      *> The BYTE image is pinned by conformance:cases/13.18.40-PICTURE/pb646_national_form_numeric_bytes (a REDEFINES
      *> over the same items) and the 85 rejection by
      *> conformance:cases/13.18.40-PICTURE/pb646-national-form-numeric-at-85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB646NF4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NNUM  PIC 9(3) USAGE NATIONAL VALUE 123.
       01 NSGN  PIC S9(3) USAGE NATIONAL SIGN IS LEADING SEPARATE VALUE -45.
       01 NED   PIC ZZ9 USAGE NATIONAL VALUE N"  7".
       01 NBOOL PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 NBZ   PIC ZZ9 USAGE NATIONAL BLANK WHEN ZERO VALUE N"  0".
       01 NBZN  PIC ZZ9 USAGE NATIONAL BLANK WHEN ZERO.
       01 GRP   USAGE NATIONAL.
          05 GL PIC 9(3) VALUE 12.
       01 GSGN  USAGE NATIONAL SIGN IS LEADING SEPARATE.
          05 GSE PIC S9(3) VALUE -45.
       01 SAMES SAME AS GSE.
       01 NG GROUP-USAGE NATIONAL VALUE N"AB123".
          05 NGA PIC N(2).
          05 NGB PIC 9(3).
       01 AG VALUE "AB123".
          05 AGA PIC X(2).
          05 AGB PIC 9(3).
       01 D3    PIC 9(3) VALUE 0.
       01 NW    PIC N(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "NNUM=[" NNUM "]"
           DISPLAY "NSGN=[" NSGN "]"
           DISPLAY "NED=[" NED "]"
           DISPLAY "NBOOL=[" NBOOL "]"
           DISPLAY "NBZ=[" NBZ "]"
           MOVE 0 TO NBZN
           DISPLAY "NBZN=[" NBZN "]"
           DISPLAY "GL=[" GL "]"
      *> 13.18.49.4 GR1/GR3/GR5 - the SAME AS subject is the target's whole description, ancestor
      *> USAGE and SIGN clauses included.
           DISPLAY "GSE=[" GSE "]"
           DISPLAY "SAMES=[" SAMES "]"
           DISPLAY "SLEN=" FUNCTION LENGTH(SAMES) " "
               FUNCTION BYTE-LENGTH(SAMES)
      *> 13.18.63.4 GR5 over a national group - the positional deposit, against its alphanumeric twin.
           DISPLAY "NG=[" NGA "][" NGB "]"
           DISPLAY "AG=[" AGA "][" AGB "]"
      *> The value is the number, not the characters: arithmetic is the DISPLAY twin's arithmetic.
           ADD 1 TO NNUM
           DISPLAY "ADD=[" NNUM "]"
           MOVE 42 TO NED
           DISPLAY "EDIT=[" NED "]"
           MOVE NED TO D3
           DISPLAY "DEEDIT=[" D3 "]"
      *> 13.18.8.4 GR1 - a zero STORED into either blank-when-zero item blanks it.
           MOVE 0 TO NBZ
           MOVE 0 TO NBZN
           DISPLAY "BZ0=[" NBZ "][" NBZN "]"
      *> 15.50.4 r1 / r2 and 13.18.60.4 GR8.
           DISPLAY "LEN=" FUNCTION LENGTH(NNUM) " " FUNCTION LENGTH(NSGN)
               " " FUNCTION LENGTH(NBOOL)
           DISPLAY "BYTES=" FUNCTION BYTE-LENGTH(NNUM) " "
               FUNCTION BYTE-LENGTH(NSGN) " " FUNCTION BYTE-LENGTH(NBOOL)
      *> 8.8.4.4.4 - the NUMERIC class condition over a usage-national numeric item.
           IF NNUM IS NUMERIC THEN DISPLAY "NUM1=YES" ELSE DISPLAY "NUM1=NO"
           END-IF
           IF NSGN IS NUMERIC THEN DISPLAY "NUM2=YES" ELSE DISPLAY "NUM2=NO"
           END-IF
      *> 8.4.3.3.4 GR3/GR6c - the slice is class and category national.
           MOVE NNUM(2:2) TO NW
           DISPLAY "REFMOD=[" NW "]"
           GOBACK.
END PROGRAM PB646NF4.
*>--- test
*> id: national_data
*> rules: [GR-13.18.40.4-1, GR-13.18.40.4-9, SR-13.18.60.3-13, GR-14.9.11.4-4, GR-14.9.11.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 / §2023:8.3.3.5 / §2023:14.6.8.5 / Table 16 — COBOL-2002 NATIONAL data.
      *> National items (USAGE NATIONAL / PIC N(n)) are UTF-16: two bytes per character position.
      *> Covers N"…" literals; MOVE national←national (left-justify, national-space pad, right
      *> truncate); alphanumeric→national widening and numeric→national conversion (Latin-1
      *> subset); literal and figurative VALUE; MOVE SPACE and INITIALIZE (national-space fill);
      *> and national comparison. (NATIONAL-EDITED is
      *> conformance:{2002,2014,2023}/pb492_national_edited - kb/Work PB492.) (NX"…",
      *> non-Latin-1 correspondence, and
      *> collating-sequence national compare are deferred. The original N2A leg — MOVE national
      *> TO alphanumeric — was REMOVED 2026-07-05: §2023:14.9.25.3 Table 16 marks that move invalid at
      *> every national-bearing edition [National row, Alphanumeric column = No]; FUNCTION
      *> DISPLAY-OF §2023:15.26 is the sanctioned narrowing, itself deferred. The negative case
      *> move-national-to-an enforces the prohibition. The .out was re-baselined the same day
      *> to FULL-WIDTH DISPLAY — trailing national spaces shown — per §2023:14.9.11.4 GR6, the
      *> established ISO posture; the legacy engine's trailing-trim is the known non-conformance.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATIONALDATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-NAME   PIC N(5).
       01 N-CODE   USAGE NATIONAL PIC N(3).
       01 N-WORK   PIC N(3).
       01 A-WORK   PIC X(5).
       01 NUM      PIC 9(3) VALUE 42.
       01 N-VAL    PIC N(4) VALUE N"OK".
       PROCEDURE DIVISION.
       MAIN.
      *> Exact fit: a 5-character national literal into PIC N(5).
           MOVE N"HELLO" TO N-NAME.
           DISPLAY "NAME=" N-NAME.
      *> Right truncation: 7 characters into 3 national positions. Correct 2-bytes-per-character
      *> sizing keeps "ABC"; a 1-byte layout would keep only "A".
           MOVE N"ABCDEFG" TO N-WORK.
           DISPLAY "TRUNC=" N-WORK.
      *> National-space padding: a 3-character value then a 1-character value must blank positions
      *> 2 and 3, so the result is "P" alone, never "WYZ".
           MOVE N"WYZ" TO N-WORK.
           DISPLAY "FILL=" N-WORK.
           MOVE N"P" TO N-WORK.
           DISPLAY "PAD=" N-WORK.
      *> Field-to-field national MOVE with right truncation (5 -> 3 positions).
           MOVE N-NAME TO N-CODE.
           DISPLAY "CODE=" N-CODE.
      *> VALUE clause holding a national literal (UTF-16-encoded at startup).
           DISPLAY "VAL=" N-VAL.
      *> Alphanumeric field -> national receiver (Latin-1 widening).
           MOVE "XY" TO A-WORK.
           MOVE A-WORK TO N-WORK.
           DISPLAY "A2N=" N-WORK.
      *> Numeric field -> national receiver (display digits, widened).
           MOVE NUM TO N-WORK.
           DISPLAY "NUM=" N-WORK.
      *> MOVE SPACE then refill: national-space fill clears positions 2..3, so the result is "Q".
           MOVE N"GHI" TO N-WORK.
           MOVE SPACE TO N-WORK.
           MOVE N"Q" TO N-WORK.
           DISPLAY "SPC=" N-WORK.
      *> INITIALIZE a national item (national-space fill), then a 1-char refill -> "R".
           MOVE N"GHI" TO N-WORK.
           INITIALIZE N-WORK.
           MOVE N"R" TO N-WORK.
           DISPLAY "INIT=" N-WORK.
      *> National comparison: equality against a literal, and character ordering.
           MOVE N"ABC" TO N-WORK.
           IF N-WORK = N"ABC" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO".
           IF N-WORK < N"ABD" THEN DISPLAY "LT=YES" ELSE DISPLAY "LT=NO".
           GOBACK.
END PROGRAM NATIONALDATA.
*>--- test
*> id: pb492-national-edited-at-85
*> rules: [GR-13.18.40.4-10]
*> portable: unverified
*>---
*> ISO 1989:2023 8.5.2.11 / 13.18.40.4 GR10 - category NATIONAL-EDITED is a COBOL-2002 introduction
*> (construct registry row national-edited-2002), so below 2002 the version-conformance pass rejects
*> the declaration with COBOL0900 naming COBOL-2002. The companion POSITIVE goldens are
*> conformance:{2002,2014,2023}/pb492_national_edited, which pin the category's rendering.
*> EXACTLY ONE 0900 is expected on the entry even though the item is ALSO class and category national
*> (8.5.2.1 Table 2): the picture-shape gate is the finer identity and the usage gate does not fire a
*> second one - RepositoryPrototypeEditionTests.NationalEditedPicture_At85_ExactlyOne0900.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB492G85.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-NE PIC NNBNN.
PROCEDURE DIVISION.
MAIN.
    MOVE N"ABCD" TO W-NE
    STOP RUN.
*>--- test
*> id: pb492_national_edited_2014
*> rules: [GR-13.18.40.4-10]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB492 - CATEGORY NATIONAL-EDITED (ISO 1989:2023 8.5.2.11, 13.18.40.4 GR10).
      *>
      *> 13.18.40.4 GR10: "To define an item as national-edited, character-string-1 shall include
      *> - at least one symbol 'N', and - at least one instance of character-1 or one of the symbols
      *> from the set 'B', '0', '/'." 13.18.40.5 rule 2's Table 7 gives the category exactly ONE type
      *> of editing, "| National-edited | Simple insertion |", and rule 3 says what that does: "Simple
      *> insertion editing results in the insertion character occupying the same character position in
      *> the edited item as the associated symbol occupies in character-string-1." GR1 makes every
      *> symbol representing a character position a NATIONAL character position ("When the usage of the
      *> subject of the entry is national, each symbol representing a character position defines a
      *> national character position"), and GR2 puts the insertion characters in the national form
      *> ("When the usage of the item being edited is national, the value is the national character
      *> representation").
      *>
      *> EVERY expected byte below is computed from GR14's per-symbol text plus rule 3, position by
      *> position - never read off a run:
      *>   N  "Each symbol 'N' represents a national character position that shall contain a character
      *>      from the computer's national character set" - a DATA position, filled from the sending
      *>      operand left to right (14.9.25.4 GR6 a: "alignment and any necessary space filling shall
      *>      take place as defined in 14.6.8").
      *>   B  "Each symbol 'B' represents a character position into which the character space will be
      *>      inserted during editing."
      *>   0  "Each symbol '0' (zero) represents a character position into which the character zero
      *>      will be inserted during editing."
      *>   /  "Each symbol '/' (slant) represents a character position into which the character slant
      *>      will be inserted during editing."
      *> and each of the four "is counted in the size of the item", so NNBNN is FIVE positions and
      *> N(2)B0/N(2) is SEVEN.
      *>
      *>   NEB   NNBNN       <- N"ABCD"  => A B [space] C D              = "AB CD"
      *>   NE0   NN0NN       <- N"ABCD"  => A B [zero]  C D              = "AB0CD"
      *>   NESL  N/N         <- N"AB"    => A [slant] B                  = "A/B"
      *>   NEMIX N(2)B0/N(2) <- N"ABCD"  => A B [space][zero][slant] C D = "AB 0/CD"
      *>   NESH  NNBNN       <- N"AB"    => the sending operand is exhausted after the two leading
      *>         data positions, so 14.6.8 space-fills the remaining ones and the 'B' still inserts
      *>         its space at position 3                                = "AB   "
      *>
      *> Editing applies to EVERY valid elementary move into the item, not only to a literal source:
      *> 14.9.25.4 GR6 - "Any necessary conversion of data from one form of internal representation to
      *> another takes place during valid elementary moves, along with any editing specified for, or
      *> de-editing implied by, the receiving data item." MOVE national -> national-edited is
      *> 14.9.25.3 Table 16's National row against the "National, National-edited" column = Yes.
      *>
      *> INITIALIZE: 14.9.20.4 GR4 - "Otherwise, the implicit statement is: MOVE sending-operand TO
      *> receiving-operand" - and GR6 c)'s table gives receiving operand national-edited the sending
      *> operand "| National-edited | Figurative constant national SPACES |". Because that implicit
      *> statement is a MOVE, GR6's editing applies to it too: the DATA positions take national spaces
      *> and each INSERTION position still takes its own character. NNBNN becomes five spaces (the
      *> 'B' inserts a space where the data would also have been a space), while NN0NN becomes
      *> "  0  " - the zero survives, which is exactly what separates editing from a plain fill.
      *>
      *> VALUE: 13.18.63.3 SR5 - "If the item is of category national or national-edited, literals in
      *> the VALUE clause shall be national literals" - and SR11 - "Editing characters in a picture
      *> character-string for an alphanumeric-edited or national-edited data item do not cause editing of
      *> the initial value when the data item is initialized", with NOTE 3: "The programmer is responsible
      *> for specifying the value of a literal associated with an alphanumeric-edited or national-edited
      *> item in edited form." So VALUE N"AB CD" is stored EXACTLY as written - the 'B' does NOT re-insert
      *> and the data positions are not re-packed - and the image is "AB CD". An ALPHANUMERIC literal
      *> there is SR5's other half and is refused:
      *> conformance:cases/13.18.63-VALUE/pb492-national-edited-value-literal-class (COBOL0898).
      *>
      *> COMPARISON: 8.5.2.1 Table 2 puts category national-edited in class NATIONAL
      *> ("| National | National<br>National-edited<br>Numeric-edited (if usage is national) |"), so
      *> the edited image compares against a national literal with no conversion.
      *>
      *> National-edited data is a COBOL-2002 introduction; the 85 rejection is
      *> conformance:cases/13.18.40-PICTURE/pb492-national-edited-at-85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB492NE4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEB      PIC NNBNN.
       01 NE0      PIC NN0NN.
       01 NESL     PIC N/N.
       01 NEMIX    PIC N(2)B0/N(2).
       01 NESH     PIC NNBNN.
       01 N-SRC    PIC N(4) VALUE N"ABCD".
       01 NEV      PIC NNBNN VALUE N"AB CD".
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"ABCD" TO NEB
           MOVE N"ABCD" TO NE0
           MOVE N"AB" TO NESL
           MOVE N"ABCD" TO NEMIX
           MOVE N"AB" TO NESH
           DISPLAY "NEB=[" NEB "]"
           DISPLAY "NE0=[" NE0 "]"
           DISPLAY "NESL=[" NESL "]"
           DISPLAY "NEMIX=[" NEMIX "]"
           DISPLAY "NESH=[" NESH "]"
      *> Field-to-field: a category-national sending ITEM into a national-edited receiver.
           MOVE N-SRC TO NEB
           DISPLAY "FLD=[" NEB "]"
      *> INITIALIZE - national SPACES into the data positions; the insertion positions keep their own
      *> characters, so NE0 still shows its zero.
           INITIALIZE NEB
           INITIALIZE NE0
           DISPLAY "INITB=[" NEB "]"
           DISPLAY "INIT0=[" NE0 "]"
      *> Class national (8.5.2.1 Table 2) - the edited image compares against a national literal.
           MOVE N"ABCD" TO NEB
           DISPLAY "VAL=[" NEV "]"
           IF NEB = N"AB CD" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO"
           GOBACK.
END PROGRAM PB492NE4.
*>--- test
*> id: pb492_national_edited_2002
*> rules: [GR-13.18.40.4-10, SR-13.18.63.3-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB492 - CATEGORY NATIONAL-EDITED (ISO 1989:2023 8.5.2.11, 13.18.40.4 GR10).
      *>
      *> 13.18.40.4 GR10: "To define an item as national-edited, character-string-1 shall include
      *> - at least one symbol 'N', and - at least one instance of character-1 or one of the symbols
      *> from the set 'B', '0', '/'." 13.18.40.5 rule 2's Table 7 gives the category exactly ONE type
      *> of editing, "| National-edited | Simple insertion |", and rule 3 says what that does: "Simple
      *> insertion editing results in the insertion character occupying the same character position in
      *> the edited item as the associated symbol occupies in character-string-1." GR1 makes every
      *> symbol representing a character position a NATIONAL character position ("When the usage of the
      *> subject of the entry is national, each symbol representing a character position defines a
      *> national character position"), and GR2 puts the insertion characters in the national form
      *> ("When the usage of the item being edited is national, the value is the national character
      *> representation").
      *>
      *> EVERY expected byte below is computed from GR14's per-symbol text plus rule 3, position by
      *> position - never read off a run:
      *>   N  "Each symbol 'N' represents a national character position that shall contain a character
      *>      from the computer's national character set" - a DATA position, filled from the sending
      *>      operand left to right (14.9.25.4 GR6 a: "alignment and any necessary space filling shall
      *>      take place as defined in 14.6.8").
      *>   B  "Each symbol 'B' represents a character position into which the character space will be
      *>      inserted during editing."
      *>   0  "Each symbol '0' (zero) represents a character position into which the character zero
      *>      will be inserted during editing."
      *>   /  "Each symbol '/' (slant) represents a character position into which the character slant
      *>      will be inserted during editing."
      *> and each of the four "is counted in the size of the item", so NNBNN is FIVE positions and
      *> N(2)B0/N(2) is SEVEN.
      *>
      *>   NEB   NNBNN       <- N"ABCD"  => A B [space] C D              = "AB CD"
      *>   NE0   NN0NN       <- N"ABCD"  => A B [zero]  C D              = "AB0CD"
      *>   NESL  N/N         <- N"AB"    => A [slant] B                  = "A/B"
      *>   NEMIX N(2)B0/N(2) <- N"ABCD"  => A B [space][zero][slant] C D = "AB 0/CD"
      *>   NESH  NNBNN       <- N"AB"    => the sending operand is exhausted after the two leading
      *>         data positions, so 14.6.8 space-fills the remaining ones and the 'B' still inserts
      *>         its space at position 3                                = "AB   "
      *>
      *> Editing applies to EVERY valid elementary move into the item, not only to a literal source:
      *> 14.9.25.4 GR6 - "Any necessary conversion of data from one form of internal representation to
      *> another takes place during valid elementary moves, along with any editing specified for, or
      *> de-editing implied by, the receiving data item." MOVE national -> national-edited is
      *> 14.9.25.3 Table 16's National row against the "National, National-edited" column = Yes.
      *>
      *> INITIALIZE: 14.9.20.4 GR4 - "Otherwise, the implicit statement is: MOVE sending-operand TO
      *> receiving-operand" - and GR6 c)'s table gives receiving operand national-edited the sending
      *> operand "| National-edited | Figurative constant national SPACES |". Because that implicit
      *> statement is a MOVE, GR6's editing applies to it too: the DATA positions take national spaces
      *> and each INSERTION position still takes its own character. NNBNN becomes five spaces (the
      *> 'B' inserts a space where the data would also have been a space), while NN0NN becomes
      *> "  0  " - the zero survives, which is exactly what separates editing from a plain fill.
      *>
      *> VALUE: 13.18.63.3 SR5 - "If the item is of category national or national-edited, literals in
      *> the VALUE clause shall be national literals" - and SR11 - "Editing characters in a picture
      *> character-string for an alphanumeric-edited or national-edited data item do not cause editing of
      *> the initial value when the data item is initialized", with NOTE 3: "The programmer is responsible
      *> for specifying the value of a literal associated with an alphanumeric-edited or national-edited
      *> item in edited form." So VALUE N"AB CD" is stored EXACTLY as written - the 'B' does NOT re-insert
      *> and the data positions are not re-packed - and the image is "AB CD". An ALPHANUMERIC literal
      *> there is SR5's other half and is refused:
      *> conformance:cases/13.18.63-VALUE/pb492-national-edited-value-literal-class (COBOL0898).
      *>
      *> COMPARISON: 8.5.2.1 Table 2 puts category national-edited in class NATIONAL
      *> ("| National | National<br>National-edited<br>Numeric-edited (if usage is national) |"), so
      *> the edited image compares against a national literal with no conversion.
      *>
      *> National-edited data is a COBOL-2002 introduction; the 85 rejection is
      *> conformance:cases/13.18.40-PICTURE/pb492-national-edited-at-85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB492NE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEB      PIC NNBNN.
       01 NE0      PIC NN0NN.
       01 NESL     PIC N/N.
       01 NEMIX    PIC N(2)B0/N(2).
       01 NESH     PIC NNBNN.
       01 N-SRC    PIC N(4) VALUE N"ABCD".
       01 NEV      PIC NNBNN VALUE N"AB CD".
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"ABCD" TO NEB
           MOVE N"ABCD" TO NE0
           MOVE N"AB" TO NESL
           MOVE N"ABCD" TO NEMIX
           MOVE N"AB" TO NESH
           DISPLAY "NEB=[" NEB "]"
           DISPLAY "NE0=[" NE0 "]"
           DISPLAY "NESL=[" NESL "]"
           DISPLAY "NEMIX=[" NEMIX "]"
           DISPLAY "NESH=[" NESH "]"
      *> Field-to-field: a category-national sending ITEM into a national-edited receiver.
           MOVE N-SRC TO NEB
           DISPLAY "FLD=[" NEB "]"
      *> INITIALIZE - national SPACES into the data positions; the insertion positions keep their own
      *> characters, so NE0 still shows its zero.
           INITIALIZE NEB
           INITIALIZE NE0
           DISPLAY "INITB=[" NEB "]"
           DISPLAY "INIT0=[" NE0 "]"
      *> Class national (8.5.2.1 Table 2) - the edited image compares against a national literal.
           MOVE N"ABCD" TO NEB
           DISPLAY "VAL=[" NEV "]"
           IF NEB = N"AB CD" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO"
           GOBACK.
END PROGRAM PB492NE2.
*>--- test
*> id: pb64t6_picture_locale_smoke
*> rules: [GR-13.18.40.4-16, GR-13.18.40.5-11, GR-14.6.6-6, FMT-13.18.40.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB64 T6 smoke — PICTURE format 2 end to end (ISO 13.18.40.2; kb/Work PB64 T6). P edits under the NAMED
      *> locale en-US (all-ASCII output: currency "$", decimal ".", grouping "," by threes, negative convention
      *> "-$n" per CurrencyNegativePattern 1, positive "+" at the determined p_sign_posn 1); Q edits under the
      *> CURRENT locale (the harness pins WISEOWL_COBOL_USER_LOCALE=INVARIANT, currency U+00A4 - witnessed by FUNCTION
      *> ORD, never printed).
      *> Hand-derived (13.18.40.5 r14/r15): -1234.50 into +$ZZZZZZ9.99 SIZE 20 - the hypothetical is
      *> "-$    1,234.50" (14: suppressed zeros sit BETWEEN the currency string and the first significant digit;
      *> the suppressed run's grouping separator becomes a space too), right-justified into 20 with space fill.
      *> The de-editing MOVE back recovers -1234.50 (14.9.25.4 GR5/GR6d). ZERO is NONNEGATIVE (the p_* fields
      *> govern): "+$        0.00". Q: 1 into $9 SIZE 2 under the invariant locale is U+00A4 then "1" - ORD is
      *> the ordinal position, code point + 1 = 165.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6SM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC +$ZZZZZZ9.99 LOCALE IS US SIZE IS 20.
       01 Q PIC $9 LOCALE SIZE 2.
       01 N PIC S9(7)V99 VALUE -1234.50.
       01 D PIC S9(7)V99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE N TO P
           DISPLAY "[" P "]"
           MOVE P TO D
           IF D = -1234.50
               DISPLAY "ROUNDTRIP OK"
           ELSE
               DISPLAY "ROUNDTRIP BAD " D
           END-IF
           MOVE ZERO TO P
           DISPLAY "[" P "]"
           MOVE 1 TO Q
           IF FUNCTION ORD(Q(1:1)) = 165 AND Q(2:1) = "1"
               DISPLAY "CURRENT LOCALE OK"
           ELSE
               DISPLAY "CURRENT LOCALE BAD " FUNCTION ORD(Q(1:1))
           END-IF
           GOBACK.
END PROGRAM PB64T6SM.
*>--- test
*> id: pb64t6_locale_edit_rules
*> rules: [GR-13.18.40.4-17, GR-13.18.40.4-18, GR-13.18.40.5-9, GR-13.18.40.5-10, GR-13.18.40.5-12, GR-13.18.40.5-13, GR-13.18.40.5-15]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB64 T6 — the format-2 editing rules battery (ISO 13.18.40.5 r14/r15, 13.18.40.4 GR16-GR18) under the
      *> NAMED locale en-US (all-ASCII: currency "$", decimal ".", grouping "," by threes, negative convention
      *> "-$n" per CurrencyNegativePattern 1, positive sign "+" at the determined p_sign_posn 1).
      *> Hand-derived expectations, each from its rule:
      *>   A +1234.50 -> "+$    1,234.50" right-justified in 20 (r14 a; suppressed zeros AND the suppressed run's
      *>     grouping separator become spaces BETWEEN the currency string and the first significant digit - r15 a
      *>     "any character position"; nothing floats).
      *>   A -1234.50 -> "-$    1,234.50" (r13 + the locale's negative convention).
      *>   de-edit A -> -1234.50 recovered (14.9.25.4 GR5/GR6 d - "may be signed").
      *>   B (all-Z picture) ZERO -> ALL 10 positions spaces, no separator, no currency, no sign (r15 b).
      *>   B 5.25 -> " $    5.25" (suppression stops at the first nonzero digit).
      *>   C (BLANK WHEN ZERO) ZERO -> all spaces (r10 precedence); 42 -> "  $0,042" (no Z - no suppression).
      *>   D SIZE 8 vs a 12-position hypothetical: the four truncated characters are ALL suppressed-zero spaces,
      *>     so the truncation is SILENT (r14 b's exemption) - "1,234.50".
      *>   E no '.' in the picture -> no decimal separator at all (GR18 - '.' is its only source).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6ER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC +$ZZZZZZ9.99 LOCALE IS US SIZE IS 20.
       01 B PIC $ZZZZ.ZZ LOCALE IS US SIZE IS 10.
       01 C PIC $9999 LOCALE IS US SIZE IS 8 BLANK WHEN ZERO.
       01 D PIC ZZZZZZ9.99 LOCALE IS US SIZE IS 8.
       01 E PIC $9999999 LOCALE IS US SIZE IS 12.
       01 N PIC S9(7)V99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1234.50 TO A
           DISPLAY "[" A "]"
           MOVE -1234.50 TO A
           DISPLAY "[" A "]"
           MOVE A TO N
           IF N = -1234.50
               DISPLAY "DEEDIT OK"
           ELSE
               DISPLAY "DEEDIT BAD " N
           END-IF
           MOVE ZERO TO B
           DISPLAY "[" B "]"
           MOVE 5.25 TO B
           DISPLAY "[" B "]"
           MOVE ZERO TO C
           DISPLAY "[" C "]"
           MOVE 42 TO C
           DISPLAY "[" C "]"
           MOVE 1234.50 TO D
           DISPLAY "[" D "]"
           MOVE 1234567 TO E
           DISPLAY "[" E "]"
           GOBACK.
END PROGRAM PB64T6ER.
*>--- test
*> id: pb535_picture_category_size_2023
*> rules: [GR-13.18.40.4-3, GR-13.18.40.4-4, GR-13.18.40.4-6, GR-13.18.40.4-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB535 - ISO 1989:2023 13.18.40.4 GR3's EIGHT CATEGORIES, each one constructible, each one
      *> sized by GR4. "A PICTURE clause defines the subject of the entry to fall into one of the following
      *> categories of data: alphabetic, alphanumeric, alphanumeric-edited, boolean, national,
      *> national-edited, numeric, numeric-edited." Three of them - boolean (GR8), national (GR9) and
      *> national-edited (GR10) - are the COBOL-2002 additions, so this is the edition at which the whole
      *> list is expressible; the introduction gate below 2002 is COBOL0900 (constructs boolean-data-2002,
      *> national-data-2002, national-edited-2002, and negative golden pb492-national-edited-at-85).
      *>
      *> FUNCTION LENGTH returns the argument's length in character or boolean positions (ISO 15.50.1), which
      *> below is GR4's count of the symbols of character-string-1 that represent a character position - GR14
      *> excluding exactly 'P', 'V' and the 'S' of an item with no SIGN SEPARATE phrase:
      *>
      *> C01 AAAA          alphabetic (GR5)          = 4     four 'A'
      *> C02 XXX9          alphanumeric (GR6)        = 4     three 'X' + one '9'
      *> C03 XX0XX         alphanumeric-edited (GR7) = 5     four 'X' + the inserted zero
      *> C04 1(4)          boolean (GR8)             = 4     four boolean positions - GR4's other half
      *> C05 N(3)          national (GR9)            = 3     three national character positions (GR1)
      *> C06 NNBNN         national-edited (GR10)    = 5     four 'N' + the inserted space
      *> C07 S9(3)V99      numeric (GR11)            = 5     five '9'; the 'S' and the 'V' are not counted
      *> C08 9(3)PP        numeric (GR11)            = 3     three '9'; neither 'P' is counted
      *> C09 ZZ,ZZ9.99     numeric-edited (GR13 a)   = 9     every symbol is a character position
      *> C10 999CR         numeric-edited (GR13 a)   = 5     GR14 counts EACH character of 'CR'
      *> C11 9(5)E+99      numeric-edited (GR13 b)   = 9     five '9', the 'E', the '+' and two '9'
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB535C23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C01 PIC AAAA.
       01 C02 PIC XXX9.
       01 C03 PIC XX0XX.
       01 C04 PIC 1(4).
       01 C05 PIC N(3).
       01 C06 PIC NNBNN.
       01 C07 PIC S9(3)V99.
       01 C08 PIC 9(3)PP.
       01 C09 PIC ZZ,ZZ9.99.
       01 C10 PIC 999CR.
       01 C11 PIC 9(5)E+99.
       PROCEDURE DIVISION.
           DISPLAY "C01=" FUNCTION LENGTH(C01)
           DISPLAY "C02=" FUNCTION LENGTH(C02)
           DISPLAY "C03=" FUNCTION LENGTH(C03)
           DISPLAY "C04=" FUNCTION LENGTH(C04)
           DISPLAY "C05=" FUNCTION LENGTH(C05)
           DISPLAY "C06=" FUNCTION LENGTH(C06)
           DISPLAY "C07=" FUNCTION LENGTH(C07)
           DISPLAY "C08=" FUNCTION LENGTH(C08)
           DISPLAY "C09=" FUNCTION LENGTH(C09)
           DISPLAY "C10=" FUNCTION LENGTH(C10)
           DISPLAY "C11=" FUNCTION LENGTH(C11)
           GOBACK.
END PROGRAM PB535C23.
*>--- test
*> id: pb535-picture-alphanumeric-combination
*> rules: [GR-13.18.40.4-6]
*> portable: unverified
*>---
      *> kb/Work PB535 - AN 'A'/'X' CHARACTER-STRING MIXED WITH SYMBOLS NO CATEGORY RULE ADMITS BESIDE THEM.
      *> ISO 1989:2023 13.18.40.4 GR6 defines category alphanumeric from "a combination of symbols from the
      *> set 'A', 'X', and '9'" and GR7 adds to that alphabet only character-1 and the symbols 'B', '0', '/';
      *> no general rule defines a category for a string that mixes 'A' or 'X' with a comma, a zero
      *> suppression symbol or an editing sign control symbol. 13.18.40.3 SR2's second obligation is what
      *> rejects them - "the allowable combinations of symbols for a PICTURE clause are specified in
      *> 13.18.40.6, Precedence rules" - so each is COBOL1935, naming the ordered pair whose Table 10 cell
      *> is blank.
      *>
      *> Before anything read symbol combination these bound category ALPHANUMERIC and their length came from
      *> a whitelist of the symbols that arm expected, so the offending symbols vanished from the size: the
      *> item was SHORTER than its picture and shifted every following member of a group image. 13.18.40.4
      *> GR4 with GR14 would make the sizes 5, 4, 4 and 5 - never the 4, 2, 2 and 3 observed.
      *>
      *> AC1  XX,XX - Table 10 row ',' has a blank 'A X' column: no 'A' or 'X' may precede a comma.
      *> AC2  AAZZ  - row 'Z *' left of the decimal point has a blank 'A X' column.
      *> AC3  XXCR  - the whole 'CR DB' column is blank, which is how the standard says CR/DB is last.
      *> AC4  ZZ9AA - row 'A X' has a blank 'Z *' column: no zero suppression symbol may precede an 'A'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB535AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AC1 PIC XX,XX.
       01 AC2 PIC AAZZ.
       01 AC3 PIC XXCR.
       01 AC4 PIC ZZ9AA.
       PROCEDURE DIVISION.
           STOP RUN.
