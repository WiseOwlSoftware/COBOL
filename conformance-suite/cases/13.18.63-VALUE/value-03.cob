      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5577-content-entry-connective
      *> rules: [SR-13.18.63.3-39]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR39 (ISO/IEC 1989:2002 §13.16.61.2 SR29):
      *> "If the word VALUE is specified, the word IS may be specified. If
      *> the word VALUES is specified, the word ARE may be specified." A
      *> content-validation entry written VALUE ... ARE VALID pairs VALUE
      *> with ARE, which the format does not print: COBOL2177.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 VALUE 1 THRU 50 ARE VALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
      *>--- test
      *> id: pb5215-group-condition-name-numeric-literal
      *> rules: [SR-13.18.63.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5215 - a condition-name whose conditional variable is a group
      *> item takes the group's characteristics (§2023:13.18.63.4 GR19;
      *> §1985:VI.5.15.5 GR1), which are alphanumeric (§2023:8.5.2.1), so a
      *> numeric literal in its VALUE clause is refused: §2023:13.18.63.3 SR4
      *> "If the item is of category alphabetic, alphanumeric, or
      *> alphanumeric-edited literals in the VALUE clause shall be alphanumeric
      *> literals" (cite.py --check OK). At COBOL-85 the same fate for the signed
      *> literal is §1985:VI.5.15.3 SR2, "A signed numeric literal must have
      *> associated with it a signed numeric PICTURE character-string", and a
      *> group has no PICTURE. The group's own VALUE clause with the same
      *> literal is refused (COBOL1657); the condition-name was not.
      *> Fails if: the program compiles at any edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5215NUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           88 G-N VALUE -1.
           05 A PIC X(2).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5215_group_condition_name_alphanumeric
      *> rules: [SR-13.18.63.3-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5215 - the legal side. An alphanumeric group item has class
      *> and category alphanumeric (§2023:8.5.2.1), and a condition-name takes its conditional
      *> variable's characteristics (§2023:13.18.63.4 GR19; §1985:VI.5.15.5 GR1),
      *> so §2023:13.18.63.3 SR4 sentence 1 ("literals in the VALUE clause shall
      *> be alphanumeric literals", cite.py --check OK) admits the nonnumeric
      *> literals below on the group G of four characters, a THRU range among
      *> them. DERIVATION: after SET G-AB TO TRUE the group holds "AB  "
      *> (aligned left, space filled), so G-AB is true, G-RNG (VALUE "AA"
      *> THRU "AZ", alphanumeric compare of "AB  " against each end after
      *> space extension) is true and G-CD is false.
      *> Fails if: a nonnumeric literal on a group's condition-name is refused.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5215OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           88 G-AB VALUE "AB".
           88 G-CD VALUE "CD".
           88 G-RNG VALUE "AA" THRU "AZ".
           05 A1 PIC X(2).
           05 A2 PIC X(2).
       PROCEDURE DIVISION.
       P1.
           SET G-AB TO TRUE.
           IF G-AB DISPLAY "G-AB TRUE" ELSE DISPLAY "G-AB FALSE".
           IF G-CD DISPLAY "G-CD TRUE" ELSE DISPLAY "G-CD FALSE".
           IF G-RNG DISPLAY "G-RNG TRUE" ELSE DISPLAY "G-RNG FALSE".
           DISPLAY "G [" G "]".
           EXIT PROGRAM.
       END PROGRAM PB5215OK.
      *>--- test
      *> id: pb598_condition_name_value_size
      *> rules: [SR-13.18.63.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> Accepted from 2002 (kb/Work PB5190): §2002:13.16.61.2 SR4 has the same
      *> "elementary item" and "explicit PICTURE" words as 2023. §1985:VI.5.15.3
      *> SR3 says "of an item" and bounds a nonnumeric literal by the PICTURE,
      *> which a condition-name has from its conditional variable (§1985:VI.5.15.5
      *> GR1), so at 85 each oversize literal below is refused (COBOL1740;
      *> pb5190-condition-name-value-oversize-1985).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB598P1.
      *> ISO 13.18.63.3 SR4 - "If the item is of category alphabetic,
      *> alphanumeric, or alphanumeric-edited literals in the VALUE
      *> clause shall be alphanumeric literals.  Alphanumeric literals
      *> in the VALUE clause of AN ELEMENTARY ITEM shall not exceed the
      *> size indicated by AN EXPLICIT PICTURE clause.  Alphanumeric
      *> literals in the VALUE clause of an alphanumeric GROUP ITEM
      *> shall not exceed the size of the group item."
      *>
      *> THE SUBJECT THE SIZE SENTENCES DO NOT NAME (kb/Work PB598).
      *> Sentences 2 and 3 bound two subjects: an elementary item and a
      *> group item.  A Format-3 entry is `88 condition-name-1
      *> value-clause .` (13.16.2) - no PICTURE clause is writable in
      *> it, so no EXPLICIT picture indicates a size - and its subject
      *> is a CONDITION-NAME (13.16.4 GR3; 13.18.63.3 SR33 - "Formats 3
      *> and 5 may be specified only when the level-number of the
      *> subject of the entry is 88"), an entry for which there is "no
      *> true concept of level" (8.5.1.3.2 item 3) and so neither an
      *> elementary item nor a group item (8.5.1.3.1).  13.18.63.4 GR19
      *> gives a condition-name its conditional variable's
      *> characteristics only IMPLICITLY - which is what "explicit"
      *> excludes.  Measured before this fix: every line below was
      *> COBOL1740, legal source rejected.
      *>
      *> AND THE STANDARD SAYS WHAT AN OVERSIZE ONE MEANS, which a size
      *> rule would make dead text:
      *>  - 8.8.4.5.3 item 2 - "The rules for comparing a conditional
      *>    variable with a condition-name value are the same as those
      *>    specified for relation conditions", so a longer literal
      *>    simply never compares equal: 8.8.4.2.7 item 2 - "If the
      *>    operands are of unequal length, comparison proceeds as
      *>    though the shorter operand were extended on the right by
      *>    sufficient alphanumeric spaces to make the operands of
      *>    equal length" - a permanently-FALSE condition.
      *>  - 14.9.39.4 GR6 - SET condition-name TO TRUE places the
      *>    literal "according to the rules for the VALUE clause"
      *>    -> 13.18.63.4 GR7 -> 14.6.8.5, "aligned at the leftmost
      *>    character position in the data item with space fill or
      *>    TRUNCATION TO THE RIGHT, as required".
      *>
      *> Every DISPLAY below is derived from those rules, not measured:
      *> T1  XV = "c"; XC is "cd"; "c " vs "cd" differs at position 2
      *>     (space < d) -> FALSE.
      *> T2  SET XC TO TRUE -> 14.6.8.5 truncates "cd" to the right into
      *>     one position -> XV = "c"; and XC is still FALSE.
      *> T3  XV = "c"; XR is the range "aa" THRU "zz" (SR26a: "aa" <
      *>     "zz", conforming).  "c " > "aa" (c > a at position 1) and
      *>     "c " < "zz" (c < z), so 14.7.8's range contains it -> TRUE.
      *> T4  XV = "A"; "A " < "aa" in the native collating sequence
      *>     -> below the range -> FALSE.
      *> T5  YV = "de"; YC is the two-member set "abc" "de"; the second
      *>     member compares equal -> TRUE.  An oversize member does not
      *>     poison the set.
      *> T6  YV = "ab"; "ab" vs "abc" differs at position 3 (space < c)
      *>     and "ab" vs "de" at position 1 -> FALSE.  An oversize
      *>     member does not match by prefix either.
      *> T7  SET YC TO TRUE takes "the value of the first literal"
      *>     (14.9.39.4 GR6) -> "abc" truncated to the right into two
      *>     positions -> YV = "ab", and YC is then FALSE.
      *> T8  The BOUNDARY: a literal of exactly the subject's size is
      *>     unaffected - ZC is "cd" over two positions -> TRUE.
      *>
      *> This program is COBOL-85 source and every rule it exercises is
      *> edition-invariant; ConditionNameValueSizeTests re-compiles the
      *> same shapes at 2002, 2014 and 2023.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XV PIC X.
          88 XC VALUE "cd".
          88 XR VALUE "aa" THRU "zz".
       01 YV PIC X(2).
          88 YC VALUE "abc" "de".
       01 ZV PIC X(2).
          88 ZC VALUE "cd".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "c" TO XV
           IF XC DISPLAY "T1=TRUE" ELSE DISPLAY "T1=FALSE" END-IF
           SET XC TO TRUE
           DISPLAY "T2=[" XV "]"
           IF XC DISPLAY "T2B=TRUE" ELSE DISPLAY "T2B=FALSE" END-IF
           MOVE "c" TO XV
           IF XR DISPLAY "T3=TRUE" ELSE DISPLAY "T3=FALSE" END-IF
           MOVE "A" TO XV
           IF XR DISPLAY "T4=TRUE" ELSE DISPLAY "T4=FALSE" END-IF
           MOVE "de" TO YV
           IF YC DISPLAY "T5=TRUE" ELSE DISPLAY "T5=FALSE" END-IF
           MOVE "ab" TO YV
           IF YC DISPLAY "T6=TRUE" ELSE DISPLAY "T6=FALSE" END-IF
           SET YC TO TRUE
           DISPLAY "T7=[" YV "]"
           IF YC DISPLAY "T7B=TRUE" ELSE DISPLAY "T7B=FALSE" END-IF
           MOVE "cd" TO ZV
           IF ZC DISPLAY "T8=TRUE" ELSE DISPLAY "T8=FALSE" END-IF
           GOBACK.
       END PROGRAM PB598P1.
      *>--- test
      *> id: pb206_value_size_alphanumeric
      *> rules: [SR-13.18.63.3-4, SR-13.18.63.3-13, 1985-SR-II.4.2-2]
      *> accept: [85]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206P1.
      *> ISO 13.18.63.3 SR4 - "If the item is of category alphabetic,
      *> alphanumeric, or alphanumeric-edited literals in the VALUE
      *> clause shall be alphanumeric literals.  Alphanumeric literals
      *> in the VALUE clause of an elementary item shall not exceed the
      *> size indicated by an explicit PICTURE clause.  Alphanumeric
      *> literals in the VALUE clause of an alphanumeric group item
      *> shall not exceed the size of the group item."
      *>
      *> THE CONFORMING HALF of kb/Work PB206.  BOTH size sentences had
      *> NO implementation anywhere in the compiler while their national
      *> (SR5) and boolean (SR10) twins had theirs, so both silently
      *> TRUNCATED: measured on c86e0bf1, `01 E1 PIC X(2) VALUE "ABCD".`
      *> displayed AB and `01 GZ VALUE "ABCDEF". 05 O1 PIC X(2).
      *> 05 O2 PIC X(2).` displayed ABCD, neither with a diagnostic.
      *> They are now COBOL1740 (negative fixtures
      *> pb206-value-oversize-elementary, pb206-group-value-oversize).
      *> A screen that also OVER-rejected would pass both of those, so
      *> THIS program pins the population the rule admits.
      *>
      *> EE / GE - the BOUNDARY.  The rule is "shall not EXCEED", so a
      *>   literal of exactly the size is conforming; an off-by-one
      *>   screen would reject these.
      *> ES - a SHORTER literal.  GR7 aligns it per 14.6.8
      *>   (left-justified, space fill), it is not a violation.
      *> GA / EA - `ALL "literal"` is a FIGURATIVE constant (8.3.3.6.2
      *>   format 6), not an alphanumeric literal, and 8.3.3.6.4 GR2 -
      *>   the branch for "the length of the string is specified in the
      *>   rules for the context", which names the VALUE clause - says
      *>   it "is repeated character by character until the size of the
      *>   resultant string is greater than or equal to the number of
      *>   character positions in the associated data item" and is then
      *>   "truncated from the right".  So a 3-character literal-1 over
      *>   4 positions is CONFORMING SOURCE seeding XYZX, and the size
      *>   screen must not measure it.  This is the arm a naive
      *>   `decoded length > size` screen breaks.
      *> GZ - the same rule for a figurative WORD: one character
      *>   (8.3.3.6.4 GR1 - the value of '0' in the runtime coded
      *>   character set) repeated to the group's four positions.
      *> 13.18.63.4 GR5 gives the group answers: the area is
      *> initialized "without consideration for the individual
      *> elementary or group items contained within this group", so the
      *> characters land positionally and each member is whatever its
      *> own description makes of the characters under it.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EE PIC X(4) VALUE "ABCD".
       01 ES PIC X(4) VALUE "AB".
       01 EA PIC X(4) VALUE ALL "PQ".
       01 GE VALUE "ABCD".
          05 GE1 PIC X(2).
          05 GE2 PIC X(2).
       01 GA VALUE ALL "XYZ".
          05 GA1 PIC X(2).
          05 GA2 PIC X(2).
       01 GZ VALUE ZEROS.
          05 GZ1 PIC X(2).
          05 GZ2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "EE=[" EE "]"
           DISPLAY "ES=[" ES "]"
           DISPLAY "EA=[" EA "]"
           DISPLAY "GE=[" GE1 "][" GE2 "]"
           DISPLAY "GA=[" GA1 "][" GA2 "]"
           DISPLAY "GZ=[" GZ1 "][" GZ2 "]"
           EXIT PROGRAM.
       END PROGRAM PB206P1.
      *>--- test
      *> id: pb4610_value_size_numeric_edited
      *> rules: [SR-13.18.63.3-4, SR-13.18.63.3-7]
      *> accept: [85, 2002, 2014, 2023]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4610P1.
      *> ISO 13.18.63.3 SR4 - "Alphanumeric literals in the VALUE
      *> clause of an elementary item shall not exceed the size
      *> indicated by an explicit PICTURE clause."  The sentence is
      *> the same in ISO/IEC 1989:2002, the 2014 FCD and 2023, so it
      *> is not a COBOL-2023 rule: kb/Work PB4610 found the compiler
      *> checking it for a NUMERIC-EDITED item only from 2023.  A
      *> numeric-edited item of usage DISPLAY is of class
      *> alphanumeric (8.5.2.1), so SR7 admits an alphanumeric
      *> literal for it and SR4's size sentence measures that literal.
      *>
      *> THE CONFORMING HALF.  The rule is "shall not EXCEED", so a
      *> literal of exactly the item's size is conforming, and the
      *> size is the EDITED picture's: the editing characters count
      *> (2002 SR8 / 2014 FCD SR8: "Editing characters in a picture
      *> character-string are included in determining the size of
      *> the data item, but do not cause editing of the initial value
      *> when the data item is initialized").  An off-by-one screen,
      *> or one that counted only the digit positions, would reject
      *> these.  The oversize literal is the negative
      *> pb4610-value-oversize-numeric-edited (COBOL1570, refused at
      *> every edition).
      *>
      *> E1  PIC ZZ9 is three character positions; "  7" is three.
      *>     No editing of the initial value, so DISPLAY shows the
      *>     literal's characters as written.
      *> E2  PIC $ZZ9.99 is seven character positions - $, Z, Z, 9,
      *>     the point, 9, 9 - four of them digit positions; "$  4.25"
      *>     is seven characters.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC ZZ9 VALUE "  7".
       01 E2 PIC $ZZ9.99 VALUE "$  4.25".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "E1=[" E1 "]"
           DISPLAY "E2=[" E2 "]"
           EXIT PROGRAM.
       END PROGRAM PB4610P1.
      *>--- test
      *> id: pb206_value_size_categories
      *> rules: [SR-13.18.63.3-5, SR-13.18.63.3-10]
      *> accept: [2014]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206P2.
      *> ISO 13.18.63.3 SR5 and SR10 - the national and boolean twins of
      *> SR4's size sentence pair, plus the SUBJECT the pair does not
      *> measure at all.  kb/Work PB206.
      *>
      *> GN - SR5 sentence 3: "National literals in the VALUE clause of
      *>   a national group item shall not exceed the size of the group
      *>   item."  8.5.2.1 - "a national group item has class and
      *>   category national"; 13.18.29.4 GR2b treats it as though it
      *>   were PICTURE N(m) with m the group's national positions.
      *>   Exactly at m is conforming (negative twin:
      *>   pb206-national-group-value-oversize).
      *> EN / EB - the ELEMENTARY sentence of each (SR5 s.2, SR10 s.2),
      *>   at their boundary.
      *> UD / UN - THE SUBJECT WITH NO SIZE.  13.18.19.3 SR1: a DYNAMIC
      *>   LENGTH item's "character-string specified in that PICTURE
      *>   clause shall be one instance of the picture symbol 'N', or
      *>   'X'", and 13.18.19.4 GR1: "The picture symbol determines the
      *>   class."  The one symbol indicates a CLASS, never a size - the
      *>   maximum is the LIMIT phrase's or implementor-defined (GR2) -
      *>   so SR4/SR5's "size indicated by an explicit PICTURE clause"
      *>   has no value here and the screen must not measure.
      *>   ⛔ MEASURED ON c86e0bf1: UN was REJECTED (COBOL0898, "the
      *>   VALUE national literal exceeds the item's 1 national
      *>   positions") while UD, the byte-for-byte same shape in the
      *>   other category, compiled and ran - legal source refused by
      *>   one arm of a two-arm rule.  Both now bind, and FUNCTION
      *>   LENGTH proves the whole literal survived rather than a
      *>   one-position truncation.
      *>   15.50.4 r6 - "If argument-1 is a dynamic-length elementary
      *>   item, the current length of argument-1 in BYTES is returned"
      *>   - so UD's eight characters are 8 and UN's FOUR national
      *>   positions are also 8 (two bytes per national position,
      *>   D-N1/D-N3).  r6 governs, not r2's national-position count,
      *>   because the item is dynamic-length.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN GROUP-USAGE NATIONAL VALUE N"ABCD".
          05 GN1 PIC N(2).
          05 GN2 PIC N(2).
       01 EN PIC N(4) VALUE N"ABCD".
       01 EB PIC 1(4) VALUE B"1010".
       01 UD PIC X DYNAMIC LENGTH VALUE "SEEDLING".
       01 UN PIC N DYNAMIC LENGTH VALUE N"SEED".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "GN=[" GN1 "][" GN2 "]"
           DISPLAY "EN=[" EN "]"
           DISPLAY "EB=[" EB "]"
           DISPLAY "UD=[" UD "] " FUNCTION LENGTH(UD)
           DISPLAY "UN=[" UN "] " FUNCTION LENGTH(UN)
           GOBACK.
       END PROGRAM PB206P2.
      *>--- test
      *> id: pb598_condition_name_value_size_national_bit
      *> rules: [SR-13.18.63.3-5, SR-13.18.63.3-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB598P2.
      *> ISO 13.18.63.3 SR5 (national) and SR10 (boolean) - each the
      *> SAME sentence pair as SR4's, over national and over boolean
      *> positions: "National literals in the VALUE clause of AN
      *> ELEMENTARY ITEM shall not exceed the size indicated by AN
      *> EXPLICIT PICTURE clause.  National literals in the VALUE clause
      *> of a national group item shall not exceed the size of the group
      *> item."  SR10 is written for boolean and reaches the
      *> condition-name format through SR24, "Syntax rules 10 and 17
      *> above apply".
      *>
      *> THE OTHER TWO ARMS of kb/Work PB598.  SR5 is an ALL FORMATS
      *> rule and SR10 is imported WHOLE by SR24, so both bind a
      *> Format-3 entry - but their SIZE sentences name only an
      *> elementary item and a group item, and a condition-name is
      *> neither (13.16.2's Format 3 admits no PICTURE clause; SR33
      *> makes the level-88 entry the subject; 8.5.1.3.2 item 3 gives it
      *> no concept of level; 13.18.63.4 GR19 gives it its conditional
      *> variable's characteristics only IMPLICITLY, which is what
      *> "explicit" excludes).  Measured before this fix: both were
      *> COBOL0898, legal source rejected - and unlike the
      *> alphanumeric arm these two had been wrong since they were
      *> written, which is why no differential case caught them (0 of
      *> 1,611 GnuCOBOL corpus members carries an oversize national or
      *> boolean level-88 literal).
      *>
      *> The CLASS half of the same rules is untouched and still binds a
      *> condition-name: N1/B1 below take only their own literal forms,
      *> which negative fixtures pin.
      *>
      *> Derived expectations:
      *> N1  NV = N"AB"; NC is N"ABC"; 8.8.4.5.3 item 2 -> relation
      *>     rules -> 8.8.4.2.9 (national operands, standard comparison
      *>     absent a locale-based national collating sequence) ->
      *>     8.8.4.2.10 item 2, "the shorter operand were extended on
      *>     the right by sufficient national spaces", so N"AB " differs
      *>     from N"ABC" at position 3 -> FALSE.
      *> N2  SET NC TO TRUE -> 14.9.39.4 GR6 -> 13.18.63.4 GR7 ->
      *>     14.6.8.5 truncation to the right -> NV = N"AB", and NC is
      *>     still FALSE.
      *> B1  BV = B"10"; BC is B"101"; 8.8.4.2.8 item 2 extends the
      *>     shorter operand "on the right by sufficient boolean zeros"
      *>     - NOT spaces; there is no boolean space - so B"100" differs
      *>     from B"101" at position 3 -> FALSE.  This is the arm a
      *>     screen that borrowed the alphanumeric rule would get wrong.
      *> B2  SET BC TO TRUE truncates B"101" into two boolean positions
      *>     -> BV = B"10" (displayed "10"), and BC is still FALSE.
      *> B3  The BOUNDARY: DC is B"10" over two positions -> TRUE.
      *>
      *> National data and boolean data are COBOL-2002 introductions
      *> (COBOL0900 below that), which is why this half of PB598's
      *> proof lives at 2002 and not at 85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV PIC N(2).
          88 NC VALUE N"ABC".
       01 BV PIC 1(2) USAGE BIT.
          88 BC VALUE B"101".
       01 DV PIC 1(2) USAGE BIT.
          88 DC VALUE B"10".
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"AB" TO NV
           IF NC DISPLAY "N1=TRUE" ELSE DISPLAY "N1=FALSE" END-IF
           SET NC TO TRUE
           DISPLAY "N2=[" NV "]"
           IF NC DISPLAY "N2B=TRUE" ELSE DISPLAY "N2B=FALSE" END-IF
           MOVE B"10" TO BV
           IF BC DISPLAY "B1=TRUE" ELSE DISPLAY "B1=FALSE" END-IF
           SET BC TO TRUE
           DISPLAY "B2=[" BV "]"
           IF BC DISPLAY "B2B=TRUE" ELSE DISPLAY "B2B=FALSE" END-IF
           MOVE B"10" TO DV
           IF DC DISPLAY "B3=TRUE" ELSE DISPLAY "B3=FALSE" END-IF
           GOBACK.
       END PROGRAM PB598P2.
      *>--- test
      *> id: pb4610_value_size_national_edited
      *> rules: [SR-13.18.63.3-5, SR-13.18.63.3-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4610P2.
      *> ISO 13.18.63.3 SR5 sentence 2 - "National literals in the
      *> VALUE clause of an elementary item shall not exceed the size
      *> indicated by an explicit PICTURE clause."  The national twin
      *> of SR4's size sentence (pb4610_value_size_numeric_edited): a
      *> numeric-edited item of usage NATIONAL is of class national
      *> (8.5.2.1 Table 2), so SR7 admits a national literal for it
      *> and this sentence measures that literal against the EDITED
      *> picture, the editing characters counted (2002 SR8).  The
      *> oversize literal is the negative
      *> pb4610-value-oversize-national-edited (COBOL0898).
      *>
      *> The rule is "shall not EXCEED", so a literal of exactly the
      *> item's size is conforming and is stored as written (no
      *> editing of the initial value).
      *> N1  PIC ZZ9 is three national positions; N"  7" is three.
      *> N2  PIC ZZ9.99 is six - Z, Z, 9, the point, 9, 9 - four of
      *>     them digit positions; N"  4.25" is six characters.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC ZZ9 USAGE NATIONAL VALUE N"  7".
       01 N2 PIC ZZ9.99 USAGE NATIONAL VALUE N"  4.25".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "N1=[" N1 "]"
           DISPLAY "N2=[" N2 "]"
           GOBACK.
       END PROGRAM PB4610P2.
      *>--- test
      *> id: pb4678_typedef_value_national_edited
      *> rules: [SR-13.18.63.3-5, SR-13.18.63.3-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4678P2.
      *> ISO 13.18.63.3 SR5 sentence 2 and SR7 hold of a VALUE literal
      *> written in a TYPE DECLARATION (13.18.58.4 GR1): the entries
      *> subordinate to it and its condition-names are part of the
      *> declaration, and 13.18.58.4 GR3 makes every other clause, the
      *> VALUE among them, assumed by the data defined with the type-name.
      *> The negatives are pb4678-typedef-unused-value-oversize-national,
      *> pb4678-typedef-unused-value-class and
      *> pb4678-typedef-group-member-condition-class.
      *>
      *> The size rule is "shall not EXCEED", so a literal of exactly the
      *> picture's size conforms (ZZ9 is three national positions).
      *> NT  an elementary type declaration; U1 takes its VALUE (GR3).
      *> GT  a group declaration: USAGE NATIONAL reaches M and K by
      *>     13.18.60.4 GR1, so both are of class national.  K has a
      *>     table VALUE (Format 2) whose literal is national too.
      *> U2  takes the group, and so M's value and the condition-name.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NT TYPEDEF PIC ZZ9 USAGE NATIONAL VALUE N"  7".
       01 GT TYPEDEF USAGE NATIONAL.
          05 M PIC ZZ9 VALUE N" 12".
             88 M-OK VALUE N" 12".
          05 K PIC ZZ9 OCCURS 2 VALUE N"  5" FROM (1).
       01 U1 TYPE NT.
       01 U2 TYPE GT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "U1=[" U1 "]"
           DISPLAY "M=[" M OF U2 "]"
           IF M-OK OF U2 DISPLAY "M-OK" END-IF
           DISPLAY "K1=[" K OF U2 (1) "]"
           GOBACK.
       END PROGRAM PB4678P2.
      *>--- test
      *> id: pb3566_numeric_edited_value_zero_figurative
      *> rules: [SR-13.18.63.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3566 - the complement of
      *> pb3566-numeric-edited-value-zero-below-2023: the FIGURATIVE
      *> constant ZERO is not a numeric literal, so the COBOL-2023
      *> permission of 13.18.63.3 SR6 (Annex E.3.3 item 43) does not
      *> gate it, and it seeds a numeric-edited item at EVERY edition.
      *> Annex E.2 item 28 records only that its stored image changed
      *> at 2023 ("The figurative constant ZERO or ZEROES with or
      *> without the ALL phrase, when used as the value for a
      *> numeric-edited data item, is now treated as the numeric
      *> literal zero, such that the result is no longer left
      *> justified or potentially a simple string of zeroes"), so this
      *> program tests ACCEPTANCE only: the images differ by edition
      *> and are pinned where they differ (value_numeric_edited); the
      *> constant line below is the one expected output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3566NEZF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F0 PIC ZZ9.99 VALUE ZERO.
       01 F1 PIC ZZ9.99 VALUE ZEROES.
       01 F2 PIC ZZ9.99 VALUE ALL ZEROS.
       01 F3 PIC ZZ9.99.
          88 F3-ZERO VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ZERO FIGURATIVES ACCEPTED"
           EXIT PROGRAM.
       END PROGRAM PB3566NEZF.
