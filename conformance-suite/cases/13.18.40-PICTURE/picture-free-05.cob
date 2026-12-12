*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4304_picture_string_50_2002
*> rules: [SR-13.18.40.3-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [picture-string-50-2002]
*>---
      *> kb/Work PB4304 - ISO 13.18.40.3 SR4: "The maximum number of characters allowed in
      *> character-string-1 is 63." (the 2023 text; python scripts/spec/cite.py --check 13.18.40.3
      *> "The maximum number of characters allowed in character-string-1 is 63" -> OK).  The
      *> number is the EDITION's: 30 at COBOL-85, 50 in the 2002 text's own SR4 (Annex F.2 item 94,
      *> "increased from 30 to 50"), 63 from COBOL-2014 (VCR row 7.46, constructs row picture-string-50-2002).
      *> Refused at COBOL-85 (bound 30): pb4304-picture-string-31-at-85.
      *> The item below is 50 written characters: the boundary of the edition that introduced
      *> the bound, so the whole picture is 50 character positions (13.18.40.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4304PICTURESTRING502002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
           MOVE ALL "Q" TO B.
           DISPLAY "SIZE=" FUNCTION LENGTH(B).
           GOBACK.
END PROGRAM PB4304PICTURESTRING502002.
*>--- test
*> id: pb4304_picture_string_63_2014
*> rules: [SR-13.18.40.3-4]
*> accept: [2014, 2023]
*> portable: unverified
*> constructs: [picture-string-63-2014]
*>---
      *> kb/Work PB4304 - ISO 13.18.40.3 SR4: "The maximum number of characters allowed in
      *> character-string-1 is 63." (the 2023 text; python scripts/spec/cite.py --check 13.18.40.3
      *> "The maximum number of characters allowed in character-string-1 is 63" -> OK).  The
      *> number is the EDITION's: 30 at COBOL-85, 50 in the 2002 text's own SR4 (Annex F.2 item 94,
      *> "increased from 30 to 50"), 63 from COBOL-2014 (VCR row 7.46, constructs row picture-string-63-2014).
      *> Refused at COBOL-85 and COBOL-2002 (bounds 30, 50): pb4304-picture-string-51-below-2014.
      *> The item below is 63 written characters: the boundary of the edition that introduced
      *> the bound, so the whole picture is 63 character positions (13.18.40.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4304PICTURESTRING632014.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
           MOVE ALL "Q" TO B.
           DISPLAY "SIZE=" FUNCTION LENGTH(B).
           GOBACK.
END PROGRAM PB4304PICTURESTRING632014.
*>--- test
*> id: pb532-picture-string-over-63
*> rules: [SR-13.18.40.3-4]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR4 - "The maximum number of characters allowed in character-string-1 is 63."
      *> 64 written X characters.  The count is over character-string-1 AS WRITTEN, not over the
      *> repeat-expanded symbol run: SR6's second sentence fixes that reading, and the expanded reading
      *> would outlaw PIC X(30000), which the positive witness tests/conformance/85/
      *> pb531_picture_repetition_factor.cob compiles.  Nothing in the PICTURE pipeline measured this
      *> length at any edition before the fix (kb/Work PB532).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB532PICTURESTRINGOVER63.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1 PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb531-picture-item-too-large
*> rules: [SR-13.18.40.3-6]
*> portable: unverified
*>---
      *> AN IMPLEMENTOR-DEFINED LIMIT, refused BY NAME.  The standard bounds a picture character-string two
      *> ways and neither bounds its EXPANSION: 13.18.40.3 SR4 bounds the 63 characters it is WRITTEN in,
      *> and SR14 bounds a numeric or fixed-point numeric-edited item to 1 through 31 DIGIT positions - an
      *> alphanumeric character-string has no such cap, and Annex A.1 carries no implementor-defined item
      *> for the maximum size of a data item.  WiseOwl COBOL fixes the maximum at 134217728 (2^27) character
      *> positions.  MEASURED BEFORE the fix: an OutOfMemoryException out of StringBuilder, with no
      *> diagnostic and no source location (kb/Work PB531).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB531PICTUREITEMTOOLARGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1 PIC X(2000000000).
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb531-picture-repetition-factor-constant
*> rules: [SR-13.18.40.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR6, second sentence - "The integer may be specified by a constant-name, in which
      *> case the length of the integer, not the length of the constant-name, is counted toward the maximum
      *> number of characters in character-string-1."  The constant-name spelling substitutes an INTEGER, so
      *> it is bound by the same first sentence: unsigned and nonzero.  reject-at names 2002+ only because
      *> the CONSTANT entry is itself a COBOL-2002 introduction.
      *> THE TWO-ARM SHAPE (kb/Work PB531): DataBinder.Constants.ExpandPicConstants rewrites
      *> (constant-name) to (integer) in the source string and hands it to the SAME expander, so before the
      *> fix this crashed identically to the literal spelling - the constant arm had been added without
      *> re-deriving the repetition factor's own syntax rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB531PICTUREREPETITIONFACTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CONSTANT-N CONSTANT AS -3.
       01 W-1 PIC 9(CONSTANT-N).
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb531-picture-repetition-factor-negative
*> rules: [SR-13.18.40.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR6 - "An unsigned nonzero integer that is enclosed in parentheses indicates
      *> the number of consecutive occurrences of the symbol that immediately precedes the left
      *> parenthesis."  UNSIGNED and NONZERO are both load-bearing, and the rule is ALL FORMATS, so it
      *> reads identically at every edition.
      *> A NEGATIVE factor carries a sign, so it is not the integer SR6 admits.  MEASURED BEFORE the fix:
      *> the binder died with an unhandled System.ArgumentOutOfRangeException out of
      *> StringBuilder.Append(char, int) - a compiler crash with no COBOL diagnostic and no source
      *> location at all (kb/Work PB531).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB531PICTUREREPETITIONFACTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1 PIC X(-3).
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb531-picture-repetition-factor-signed
*> rules: [SR-13.18.40.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR6 - "An unsigned nonzero integer that is enclosed in parentheses indicates
      *> the number of consecutive occurrences of the symbol that immediately precedes the left
      *> parenthesis."  UNSIGNED and NONZERO are both load-bearing, and the rule is ALL FORMATS, so it
      *> reads identically at every edition.
      *> A SIGNED POSITIVE factor is equally excluded - "an UNSIGNED nonzero integer".  This arm used to
      *> be accepted SILENTLY: PIC X(+3) expanded to XXX with no diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB531PICTUREREPETITIONFACTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1 PIC X(+3).
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb531-picture-repetition-factor-zero
*> rules: [SR-13.18.40.3-6]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR6 - "An unsigned nonzero integer that is enclosed in parentheses indicates
      *> the number of consecutive occurrences of the symbol that immediately precedes the left
      *> parenthesis."  UNSIGNED and NONZERO are both load-bearing, and the rule is ALL FORMATS, so it
      *> reads identically at every edition.
      *> A ZERO factor is excluded by "NONZERO".  It is doubly excluded for a numeric character-string by
      *> SR14 ("the number of digit positions described by character-string-1 shall range from 1 through
      *> 31"), but the rule that is broken FIRST, and for every category alike, is SR6 - which is why the
      *> diagnostic names it rather than a category rule that happens to catch the shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB531PICTUREREPETITIONFACTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1 PIC X(0).
       PROCEDURE DIVISION.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb569-picture-comma-not-last
*> rules: [SR-13.18.40.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR7: "If the symbol ',' or the symbol '.' is the last symbol of
      *> character-string-1, the PICTURE clause shall be the last clause of the data description entry
      *> and shall be followed immediately (without an intervening separator space) by the separator
      *> period." In "999,, USAGE" the first ',' is followed by ',' - a picture symbol - and the second
      *> by a space - a separator (8.3.5 rule 2) - so character-string-1 is "999," and USAGE follows it.
      *> kb/Work PB569: PICMODE trims ONE trailing separator and nothing re-examined SR7, so this bound
      *> the legal "PIC 999,." item silently at every edition. Refused COBOL2419.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB569N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC 999,, USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12 TO W1
           DISPLAY "[" W1 "]"
           STOP RUN.
*>--- test
*> id: pb569-picture-period-not-last
*> rules: [SR-13.18.40.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR7 - the '.' arm of the same rule (see pb569-picture-comma-not-last). In
      *> "999., VALUE" the '.' is followed by ',' - so it is a picture symbol, not the separator period
      *> (8.3.5 rule 3 needs a following space) - and the ',' by a space, a separator (8.3.5 rule 2):
      *> character-string-1 is "999." and VALUE follows it. kb/Work PB569's refutation called the '.'
      *> arm structurally enforced; it is not - this compiled silently at every edition as [000.].
      *> Refused COBOL2419.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB569N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC 999., VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" W1 "]"
           STOP RUN.
*>--- test
*> id: pb533-picture-editing-extended-letter
*> rules: [SR-13.18.40.3-8]
*> portable: unverified
*>---
      *> kb/Work PB533 - SR8's "basic letter". ISO 1989:2023 13.18.40.3 SR8: "Character-1 shall be any basic
      *> letter in the COBOL character set except those specified in a CURRENCY-SIGN clause or a basic letter
      *> character A, B, C, D, E, N, P, R, S, V, X, Z or their lowercase equivalents." 8.1.3.1 Table 1 fixes the
      *> COBOL character repertoire as basic letters, basic digits, basic special characters and EXTENDED
      *> letters - four distinct rows - and the basic letters are A-Z and a-z. An extended letter (Annex B)
      *> is therefore NOT a basic letter, so a PICTURE EDITING phrase that names one as character-1 is illegal
      *> source. The validator asked char.IsLetter, which admits every Unicode letter, so each of these
      *> compiled and rendered exactly like the legal `PIC 99T99 EDITING T IS ":"`; it now asks the ONE
      *> basic-letter predicate (CobolCharacterRepertoire.IsBasicLetter) and the diagnostic is COBOL1591.
      *> The EDITING phrase is a COBOL-2023 introduction (the edition gate refuses it below), so only 2023 is
      *> asked.
      *>
      *> NC1  LATIN CAPITAL LETTER E WITH ACUTE (U+00C9) - the adjudicator's own probe.
      *> NC2  GREEK SMALL LETTER ALPHA (U+03B1) - a lowercase extended letter outside Latin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB533NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC1 PIC 99É99 EDITING É IS ":".
       01 NC2 PIC 99α99 EDITING α IS ":".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb533_editing_char1_basic_letters
*> rules: [SR-13.18.40.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB533 - SR8's basic letters, the POSITIVE control for the extended-letter negative. ISO
      *> 1989:2023 13.18.40.3 SR8: "Character-1 shall be any basic letter in the COBOL character set except
      *> those specified in a CURRENCY-SIGN clause or a basic letter character A, B, C, D, E, N, P, R, S, V, X,
      *> Z or their lowercase equivalents." 8.1.3.1 Table 1: the basic letters are A-Z and a-z. So an UPPERCASE
      *> basic letter outside the excluded set (T) and a LOWERCASE one (g) are both legal character-1, and the
      *> predicate that turns an extended letter away (CobolCharacterRepertoire.IsBasicLetter) must not turn
      *> either of these away. 13.18.40.5 rule 3: character-1 is a simple
      *> insertion editing symbol, so its literal is inserted at its
      *> position: 1230 into 99T99 reads 12:30, and into 99g99 with the
      *> literal "/" it reads 12/30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB533POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC 99T99 EDITING T IS ":".
       01 W2 PIC 99g99 EDITING g IS "/".
       PROCEDURE DIVISION.
           MOVE 1230 TO W1 W2.
           DISPLAY "W1=[" W1 "] W2=[" W2 "]".
           GOBACK.
END PROGRAM PB533POS.
