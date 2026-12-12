      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3373_literal_lists_beside_the_residue
      *> rules: [FMT-12.3.5.2, FMT-12.3.6.2, FMT-12.3.7.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> kb/Work PB3373 - the error production of a closed clause list now opens at a literal as it
      *> does at a word, so a literal LIST that a clause of the list owns (an ALPHABET or CLASS clause's
      *> literals, a level-88 entry's VALUES) could also be read as the clause's end and a foreign run.
      *> The reading that keeps the literals in their clause wins, so this LEGAL program means what it
      *> says.  Under ALPHABET AL-REV, "Z" "Y" and then "X" THRU "A" (ISO 12.3.7.4 GR7 k) 5: the
      *> consecutive native characters, "in either ascending or descending sequence"), B collates
      *> AFTER Y, so B > Y is true; the CLASS HEXDIG set holds 0 to 9 and A to F of the native set
      *> (GR12), so F, its end, is in it under every native set; B is no
      *> vowel and is one of A B C. B > Y holds under every native set: Y
      *> is listed second, and B follows it inside the X THRU A run or in
      *> the residue after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3373PS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. GENERIC-BOX.
       OBJECT-COMPUTER. GENERIC-BOX
           PROGRAM COLLATING SEQUENCE IS AL-REV.
       SPECIAL-NAMES.
           ALPHABET AL-REV IS "Z" "Y" "X" THRU "A"
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-C PIC X VALUE "B".
          88 W-VOWEL VALUES "A" "E" "I" "O" "U".
          88 W-EARLY VALUES "A" "B" "C".
       01 W-Y PIC X VALUE "Y".
       01 W-H PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-VOWEL
               DISPLAY "P3373PS VOWEL"
           ELSE
               DISPLAY "P3373PS CONSONANT"
           END-IF.
           IF W-EARLY
               DISPLAY "P3373PS EARLY"
           ELSE
               DISPLAY "P3373PS LATE"
           END-IF.
           IF W-H IS HEXDIG
               DISPLAY "P3373PS HEX"
           ELSE
               DISPLAY "P3373PS NOT-HEX"
           END-IF.
           IF W-C > W-Y
               DISPLAY "P3373PS REVERSED"
           ELSE
               DISPLAY "P3373PS NATIVE"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P3373PS.
      *>--- test
      *> id: pb3390_integer_lists_beside_the_residue
      *> rules: [FMT-12.3.6.2, FMT-12.3.7.2, FMT-12.4.5.1]
      *> accept: [85]
      *>---
      *> kb/Work PB3390 - outside the data division the closed formats' error
      *> production now opens and continues at an unsigned integer (no
      *> level-number can follow those lists), so an integer that a clause
      *> of the list owns could also be read as the clause's end and a
      *> foreign run. The reading that keeps the integers in their clause
      *> wins, so this LEGAL program means what it says: the 85 MEMORY SIZE
      *> and SEGMENT-LIMIT clauses (IS omitted), the SYMBOLIC CHARACTERS
      *> integer list SC-B SC-D ARE 2 4 and SELECT ... RESERVE 2 AREAS.
      *> ISO 12.3.7.4 GR11 b): a symbolic character is "the coded character
      *> at ordinal position integer-1 ... in the character set referenced
      *> by alphabet-name-3"; GR7 k) 2.: the literals' order "specifies, in
      *> ascending sequence, the ordinal number of the character". AL-LIT
      *> is "A" "B" "C" "D", so ordinals 2, 3 and 4 are B, C and D: BCD.
      *> kb/Work PB6844: the program moves each symbolic character to a data
      *> item and compares the items with "BCD", then DISPLAYs the literal
      *> verdict: the form of a DISPLAYed symbolic character is the
      *> implementor's (§1985:VI.4.5.4 GR8), and a relation condition must
      *> reference a variable (§1985:VI.6.3.1.1 p3), which a symbolic
      *> character, a figurative constant (§1985:III.2), is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3390IL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. GENERIC-BOX.
       OBJECT-COMPUTER. GENERIC-BOX
           MEMORY SIZE 8000 CHARACTERS
           SEGMENT-LIMIT 49.
       SPECIAL-NAMES.
           ALPHABET AL-LIT IS "A" "B" "C" "D"
           SYMBOLIC CHARACTERS SC-B SC-D ARE 2 4 IN AL-LIT
           SYMBOLIC CHARACTERS SC-C IS 3 IN AL-LIT.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "p3390il.dat"
               RESERVE 2 AREAS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-BCD.
           05 W-B PIC X.
           05 W-C PIC X.
           05 W-D PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SC-B TO W-B.
           MOVE SC-C TO W-C.
           MOVE SC-D TO W-D.
           IF W-BCD = "BCD"
               DISPLAY "BCD"
           ELSE
               DISPLAY "NOT BCD".
           EXIT PROGRAM.
       END PROGRAM P3390IL.
      *>--- test
      *> id: pb3391-special-names-locale-shape-word
      *> rules: [FMT-12.3.7.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3391 - the CLOSED ISO 12.3.7.2 general format of the SPECIAL-NAMES paragraph
      *> prints no clause FOO BAR IS "x": no alternative of the list takes a word, a word, IS and a
      *> literal but the LOCALE clause, whose first word is LOCALE. That clause is recognized by the
      *> TEXT of its word: the word run FOO BAR cannot continue at the reserved word IS, the LOCALE
      *> clause was the one reading left, and its word test refused FOO, so the parse used to stop at
      *> a bare COBOL0001 "cannot parse construct near 'FOO'" plus a false "a data-name is expected
      *> here" at the literal. FOO is now refused BY NAME in the SPECIAL-NAMES paragraph's format
      *> (COBOL1970), the one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3391SN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           FOO BAR IS "x".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3391SN".
           STOP RUN.
      *>--- test
      *> id: pb5171-currency-sign-twice
      *> rules: [FMT-12.3.7.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5171. From 2002 the CURRENCY SIGN clause carries an
      *> ellipsis (§2023:12.3.7.2 "[ CURRENCY SIGN IS literal-7 [ WITH PICTURE
      *> SYMBOL literal-8 ] ] ..."), so two clauses with two currency symbols
      *> are legal and each serves its PICTURE strings (§2023:12.3.7.4 GR13:
      *> "it is used to determine which symbol shall be used in a
      *> character-string" of a PICTURE clause; cite.py: OK). A is L12, B is
      *> M12. COBOL-85 takes one clause
      *> (pb5171-currency-sign-twice-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5171CT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "L"
           CURRENCY SIGN IS "M".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC L99.
       01  B-ITEM PIC M99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO A-ITEM B-ITEM.
           DISPLAY A-ITEM " " B-ITEM.
           GOBACK.
       END PROGRAM PB5171CT.
      *>--- test
      *> id: pb5171-decimal-point-twice
      *> rules: [FMT-12.3.7.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5171. §2023:12.3.7.2 prints "[ DECIMAL-POINT IS COMMA ]"
      *> with no ellipsis, as §1985:VI.4.5.2, §2002:12.2.6.1 and
      *> §2014:12.3.6.1 do, and §2023:5.2.7 gives repetition only where an
      *> ellipsis stands. The second DECIMAL-POINT clause, line 18, is
      *> refused COBOL2423 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5171DP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: pb5213-currency-picture-is-symbol
      *> rules: [FMT-12.3.7.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5213 - the CURRENCY SIGN clause's phrase is
      *> [ WITH PICTURE SYMBOL literal-8 ] (cite.py --check
      *> "§2023:12.3.7.2" "WITH PICTURE SYMBOL literal-8" OK): it
      *> prints no IS between PICTURE and SYMBOL, so PICTURE IS SYMBOL
      *> is refused at IS, at every edition that has the phrase (2002
      *> on). It fails when the lexer skips the IS after PICTURE as the
      *> PICTURE clause's optional word: the clause then compiled as
      *> WITH PICTURE SYMBOL "#" and the program displayed EUR1.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5213CUR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE IS SYMBOL "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC #9.99 VALUE 1.5.
       PROCEDURE DIVISION.
       P1.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: pb5172-class-in-alphabet-at-85
      *> rules: [GR-12.3.7.4-12]
      *> portable: unverified
      *>---
      *> kb/Work PB5172 - the edition half of pb5172_class_in_alphabet_2002. §1985:VI.4.5.2 prints the CLASS clause
      *> with no IN phrase, and §1985:VI.4.5.4 GR10 takes a numeric literal as "The ordinal number of a character
      *> within the native character set". Expected: COBOL0900 at 85, at the IN phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5172NCI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" "Y"
           CLASS C1 IS 1 THRU 2 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(2) VALUE "ZY".
       PROCEDURE DIVISION.
       P1.
           IF W IS C1 DISPLAY "TRUE" ELSE DISPLAY "FALSE".
           STOP RUN.
      *>--- test
      *> id: pb5172_class_in_alphabet_2002
      *> rules: [GR-12.3.7.4-12]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5172 - the CLASS clause's IN alphabet-name phrase. §2023:12.3.7.4 GR12 a: a numeric literal is "the
      *> ordinal number of a character within the relevant native character set, or, when the IN phrase is
      *> specified, within the character set referenced by alphabet-name-4". AL lists "Z" then "Y", so in AL ordinal
      *> 1 is Z and ordinal 2 is Y: W ("ZY") is in C1 (IN-ALPHABET TRUE). C2 has no IN phrase, so its ordinals 1
      *> and 2 are the first two native characters, neither Z nor Y (NATIVE FALSE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5172CI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" "Y"
           CLASS C1 IS 1 THRU 2 IN AL
           CLASS C2 IS 1 THRU 2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(2) VALUE "ZY".
       PROCEDURE DIVISION.
       P1.
           IF W IS C1 DISPLAY "IN-ALPHABET TRUE"
               ELSE DISPLAY "IN-ALPHABET FALSE".
           IF W IS C2 DISPLAY "NATIVE TRUE"
               ELSE DISPLAY "NATIVE FALSE".
           GOBACK.
       END PROGRAM PB5172CI.
      *>--- test
      *> id: pb1094_dynamic_length_structure_elementary_record
      *> rules: [GR-12.3.7.4-18, GR-12.3.7.4-19]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB1094 - a record that IS a dynamic-length item names
      *> its structure the same way a member does (ISO 12.3.7.4 GR18 and
      *> GR19; docs/CONFORMANCE.md section 3 D-DL3), and with no table
      *> beside it the structure ITSELF says where the data ends on a
      *> READ.  GR18: the data is prefixed by a binary length field,
      *> two characters for SHORT PREFIXED, most significant byte first
      *> (DOC-A.1-205), counting character positions.  GR19: a delimiter
      *> directly follows the data - "data of the length of an
      *> alphanumeric character in which all bit positions contain
      *> binary zeroes" and, for a national item, "the length of a
      *> national character" (two bytes, D-N1: a national record is its
      *> UTF-16BE byte pairs).  A second description of the same file
      *> (a dynamic-length record with no structure) reads each record
      *> as the characters the file holds, and each character's code
      *> (FUNCTION ORD less one) is displayed.  Expected codes, derived
      *> from GR18 and GR19:
      *>   SHORT PREFIXED "HELLO"   0 5 72 69 76 76 79   (7 characters)
      *>   SHORT PREFIXED empty     0 0
      *>   DELIMITED "AB"           65 66 0
      *>   DELIMITED empty          0
      *>   national DELIMITED "AB"  0 65 0 66 0 0        (delimiter = 2)
      *>   national SHORT PREFIXED "AB"  0 2 0 65 0 66   (2 positions)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1094-ELEMENTARY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-DELIM IS DELIMITED.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SHORT ASSIGN TO "pb1094ele1.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F-DELIM ASSIGN TO "pb1094ele2.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F-NDEL ASSIGN TO "pb1094ele3.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F-NSHORT ASSIGN TO "pb1094ele4.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RAW-FILE ASSIGN USING RAW-NAME
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-SHORT.
       01 R-SHORT PIC X DYNAMIC LENGTH DS-SHORT.
       FD F-DELIM.
       01 R-DELIM PIC X DYNAMIC LENGTH DS-DELIM.
       FD F-NDEL.
       01 R-NDEL PIC N DYNAMIC LENGTH DS-DELIM.
       FD F-NSHORT.
       01 R-NSHORT PIC N DYNAMIC LENGTH DS-SHORT.
       FD RAW-FILE.
       01 RAW PIC X DYNAMIC LENGTH.
       WORKING-STORAGE SECTION.
       01 RAW-NAME PIC X(20).
       01 I   PIC 9(4).
       01 N   PIC 999.
       01 CODE-VALUE PIC 9(4).
       01 LINE-LEN PIC 9(4).
       01 MORE PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-SHORT F-DELIM F-NDEL F-NSHORT.
           MOVE "HELLO" TO R-SHORT.
           WRITE R-SHORT.
           MOVE "" TO R-SHORT.
           WRITE R-SHORT.
           MOVE "AB" TO R-DELIM.
           WRITE R-DELIM.
           MOVE "" TO R-DELIM.
           WRITE R-DELIM.
           MOVE N"AB" TO R-NDEL.
           WRITE R-NDEL.
           MOVE N"AB" TO R-NSHORT.
           WRITE R-NSHORT.
           CLOSE F-SHORT F-DELIM F-NDEL F-NSHORT.
           MOVE "pb1094ele1.seq" TO RAW-NAME.
           PERFORM DUMP-RAW.
           MOVE "pb1094ele2.seq" TO RAW-NAME.
           PERFORM DUMP-RAW.
           MOVE "pb1094ele3.seq" TO RAW-NAME.
           PERFORM DUMP-RAW.
           MOVE "pb1094ele4.seq" TO RAW-NAME.
           PERFORM DUMP-RAW.
      *> Read back through the typed descriptions.
           MOVE "QQQQQQ" TO R-SHORT R-DELIM.
           MOVE N"QQQQ" TO R-NDEL R-NSHORT.
           OPEN INPUT F-SHORT F-DELIM F-NDEL F-NSHORT.
           READ F-SHORT.
           DISPLAY "SHORT [" R-SHORT "] " FUNCTION LENGTH(R-SHORT).
           READ F-SHORT.
           DISPLAY "SHORT [" R-SHORT "] " FUNCTION LENGTH(R-SHORT).
           READ F-DELIM.
           DISPLAY "DELIM [" R-DELIM "] " FUNCTION LENGTH(R-DELIM).
           READ F-DELIM.
           DISPLAY "DELIM [" R-DELIM "] " FUNCTION LENGTH(R-DELIM).
           READ F-NDEL.
           DISPLAY "NDEL  [" R-NDEL "] " FUNCTION LENGTH(R-NDEL).
           READ F-NSHORT.
           DISPLAY "NSHORT [" R-NSHORT "] " FUNCTION LENGTH(R-NSHORT).
           CLOSE F-SHORT F-DELIM F-NDEL F-NSHORT.
           GOBACK.
       DUMP-RAW.
           OPEN INPUT RAW-FILE.
           MOVE "Y" TO MORE.
           PERFORM UNTIL MORE = "N"
               READ RAW-FILE
                   AT END MOVE "N" TO MORE
                   NOT AT END PERFORM SHOW-CODES
               END-READ
           END-PERFORM.
           CLOSE RAW-FILE.
       SHOW-CODES.
           MOVE FUNCTION LENGTH(RAW) TO LINE-LEN.
           DISPLAY "LEN " LINE-LEN " CODES" WITH NO ADVANCING.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > LINE-LEN
               COMPUTE CODE-VALUE = FUNCTION ORD(RAW(I:1)) - 1
               MOVE CODE-VALUE TO N
               DISPLAY " " N WITH NO ADVANCING
           END-PERFORM.
           DISPLAY " ".
       END PROGRAM PB1094-ELEMENTARY.
      *>--- test
      *> id: pb1094_dynamic_length_structure_record_image
      *> rules: [GR-12.3.7.4-18, GR-12.3.7.4-19]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB1094 - the DYNAMIC LENGTH STRUCTURE of a
      *> dynamic-length item is the item's physical form in the record a
      *> file carries (ISO 12.3.7.4 GR18 and GR19; docs/CONFORMANCE.md
      *> section 3 D-DL3).  GR18: "data described with
      *> dynamic-length-structure-name-1 is prefixed by a length field",
      *> a signed or unsigned binary field, four characters for PREFIXED
      *> and two for SHORT PREFIXED (GR18's table: 2147483647 and
      *> 4294967295 need 32 bits, 32767 and 65535 need 16); this
      *> implementation's binary byte order is most significant byte
      *> first (DOC-A.1-205).  GR19: "a delimiter shall directly follow
      *> the data", one alphanumeric character position of zero bits.
      *> A structure with both phrases has the length field first and
      *> the delimiter last.  An item whose DYNAMIC LENGTH clause names
      *> no structure (13.18.19.3 SR3) is the implementor's: bare data.
      *> The program never sees those characters (8.5.1.11.2: a
      *> variable-length item behaves as though contiguous with its
      *> neighbors in a procedural operation), so the record is read
      *> back through a SECOND description of the same file - a
      *> dynamic-length record with no structure, whose content is the
      *> record's characters as the file holds them - and each
      *> character's code (FUNCTION ORD less one) is displayed.  The
      *> expected codes below are derived from GR18 and GR19, never
      *> read from a run: record 1 is
      *>   K  "KK"                       75 75
      *>   A  DELIMITED "AB"             65 66 0
      *>   B  SHORT PREFIXED "CDE"       0 3 67 68 69
      *>   C  PREFIXED DELIMITED "F"     0 0 0 1 70 0
      *>   D  SIGNED PREFIXED "GH"       0 0 0 2 71 72
      *>   E  no structure "IJK"         73 74 75
      *>   G  SIGNED SHORT PREFIXED "L"  0 1 76
      *>   Z  "Z"                        90
      *> and record 2 holds every dynamic item empty, so each structure
      *> shows alone: 0 (A's delimiter), 0 0 (B), 0 0 0 0 0 (C),
      *> 0 0 0 0 (D), nothing (E), 0 0 (G).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1094-IMAGE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-DELIM IS DELIMITED
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-BOTH IS DELIMITED PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-SIGNED IS SIGNED PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-SSHORT IS SIGNED SHORT PREFIXED.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TYPED-FILE ASSIGN TO "pb1094img.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RAW-FILE ASSIGN TO "pb1094img.seq"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD TYPED-FILE.
       01 TR.
          05 TK PIC X(2).
          05 TA PIC X DYNAMIC LENGTH DS-DELIM.
          05 TB PIC X DYNAMIC LENGTH DS-SHORT.
          05 TC PIC X DYNAMIC LENGTH DS-BOTH.
          05 TD PIC X DYNAMIC LENGTH DS-SIGNED.
          05 TE PIC X DYNAMIC LENGTH.
          05 TG PIC X DYNAMIC LENGTH DS-SSHORT.
          05 TZ PIC X(1).
       FD RAW-FILE.
       01 RAW PIC X DYNAMIC LENGTH.
       WORKING-STORAGE SECTION.
       01 I   PIC 9(4).
       01 N   PIC 999.
       01 CODE-VALUE PIC 9(4).
       01 LINE-LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TYPED-FILE.
           MOVE "KK" TO TK.
           MOVE "AB" TO TA.
           MOVE "CDE" TO TB.
           MOVE "F" TO TC.
           MOVE "GH" TO TD.
           MOVE "IJK" TO TE.
           MOVE "L" TO TG.
           MOVE "Z" TO TZ.
           WRITE TR.
           MOVE "YY" TO TK.
           MOVE "" TO TA TB TC TD TE TG.
           MOVE "W" TO TZ.
           WRITE TR.
           CLOSE TYPED-FILE.
      *> What the file holds, through the second description.
           OPEN INPUT RAW-FILE.
           PERFORM 2 TIMES
               READ RAW-FILE
                   AT END DISPLAY "END"
                   NOT AT END PERFORM SHOW-CODES
               END-READ
           END-PERFORM.
           CLOSE RAW-FILE.
      *> What the program gets back through the typed description.
           MOVE "ZZ" TO TK.
           MOVE "QQQQQQ" TO TA TB TC TD TE TG.
           MOVE "?" TO TZ.
           OPEN INPUT TYPED-FILE.
           PERFORM 2 TIMES
               READ TYPED-FILE
                   AT END DISPLAY "END"
                   NOT AT END PERFORM SHOW-TYPED
               END-READ
           END-PERFORM.
           CLOSE TYPED-FILE.
           GOBACK.
       SHOW-CODES.
           MOVE FUNCTION LENGTH(RAW) TO LINE-LEN.
           DISPLAY "LEN " LINE-LEN " CODES" WITH NO ADVANCING.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > LINE-LEN
               COMPUTE CODE-VALUE = FUNCTION ORD(RAW(I:1)) - 1
               MOVE CODE-VALUE TO N
               DISPLAY " " N WITH NO ADVANCING
           END-PERFORM.
           DISPLAY " ".
       SHOW-TYPED.
           DISPLAY TK "[" TA "][" TB "][" TC "][" TD "][" TE "]["
               TG "]" TZ " " FUNCTION LENGTH(TA) "/"
               FUNCTION LENGTH(TB) "/" FUNCTION LENGTH(TC) "/"
               FUNCTION LENGTH(TD) "/" FUNCTION LENGTH(TE) "/"
               FUNCTION LENGTH(TG).
       END PROGRAM PB1094-IMAGE.
      *>--- test
      *> id: pb1094_dynamic_length_structure_organizations
      *> rules: [GR-12.3.7.4-19]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB1094 - every organization and the sort carry a
      *> record whose dynamic-length members name a DYNAMIC LENGTH
      *> STRUCTURE in the form GR18 and GR19 of ISO 12.3.7.4 give it
      *> (length field before the data, delimiter after), and a key that
      *> follows such a member is found where the record puts it, not
      *> where the unstructured record would (12.4.5.12.3 SR4: a key
      *> lies within the first n bytes, n the minimum record size;
      *> 14.9.40.4 GR2: the key data items order the SORT).  A record
      *> that holds a structured member CONTAINS its length field and
      *> delimiter
      *> (docs/CONFORMANCE.md section 3 D-DL3), so 13.18.43.4 GR8's size
      *> counts them: IX's smallest record is 2 (D3's length field) + 3
      *> (key) + 1 (D4's delimiter) + 10 (PAD) = 16 bytes, and its key
      *> reaches byte 2 + 5 + 3 = 10 at most.  The expected lines
      *> follow from the values written, which every organization must
      *> give back unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1094-ORGS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-DELIM IS DELIMITED
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "pb1094org.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK.
           SELECT IF30 ASSIGN TO "pb1094org.if30"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS YK.
           SELECT RL ASSIGN TO "pb1094org.rel"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT SQ ASSIGN TO "pb1094org.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GV ASSIGN TO "pb1094org.giv"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "pb1094org.srt".
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 XR.
          05 D3 PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 5.
          05 XK PIC X(3).
          05 D4 PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
          05 PAD PIC X(10).
       FD IF30 RECORD CONTAINS 40 CHARACTERS.
       01 YR.
          05 D5 PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 5.
          05 YK PIC X(3).
          05 D6 PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
       FD RL.
       01 RR.
          05 E1 PIC X DYNAMIC LENGTH DS-SHORT.
          05 E2 PIC X(2).
       FD SQ.
       01 SQR.
          05 QA PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
          05 QK PIC X(3).
          05 QC PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 8.
          05 QPAD PIC X(10).
       FD GV.
       01 GVR.
          05 GA PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
          05 GK PIC X(3).
          05 GC PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 8.
          05 GPAD PIC X(10).
       SD SF.
       01 SR.
          05 SA PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
          05 SK PIC X(3).
          05 SC PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 8.
          05 SPAD PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(2).
       01 MORE PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
      *> INDEXED, variable-length records: the key follows D3.
           OPEN OUTPUT IX.
           MOVE "AB" TO D3.
           MOVE "K01" TO XK.
           MOVE "CD" TO D4.
           WRITE XR.
           MOVE "EFG" TO D3.
           MOVE "K02" TO XK.
           MOVE "H" TO D4.
           WRITE XR.
           MOVE "" TO D3.
           MOVE "K03" TO XK.
           MOVE "IJKLM" TO D4.
           WRITE XR.
           CLOSE IX.
           OPEN I-O IX.
           MOVE "K02" TO XK.
           READ IX KEY IS XK.
           DISPLAY "IX K02 [" D3 "] [" D4 "]".
           MOVE "NEW" TO D4.
           REWRITE XR.
           MOVE "K01" TO XK.
           DELETE IX RECORD.
           MOVE LOW-VALUES TO XK.
           START IX KEY IS NOT LESS THAN XK.
           MOVE "Y" TO MORE.
           PERFORM UNTIL MORE = "N"
               READ IX NEXT RECORD
                   AT END MOVE "N" TO MORE
                   NOT AT END
                       DISPLAY "IX NEXT " XK " [" D3 "] [" D4 "]"
               END-READ
           END-PERFORM.
           CLOSE IX.
      *> INDEXED, fixed-length records (Format 1): the fixed form.
           OPEN OUTPUT IF30.
           MOVE "AB" TO D5.
           MOVE "K01" TO YK.
           MOVE "CD" TO D6.
           WRITE YR.
           MOVE "EFGHI" TO D5.
           MOVE "K02" TO YK.
           MOVE "J" TO D6.
           WRITE YR.
           CLOSE IF30.
           OPEN INPUT IF30.
           MOVE "K02" TO YK.
           READ IF30 KEY IS YK.
           DISPLAY "IF30 K02 [" D5 "] [" D6 "]".
           MOVE "K01" TO YK.
           READ IF30 KEY IS YK.
           DISPLAY "IF30 K01 [" D5 "] [" D6 "]".
           CLOSE IF30.
      *> RELATIVE.
           OPEN OUTPUT RL.
           MOVE 3 TO RK.
           MOVE "RELATIVE" TO E1.
           MOVE "ZZ" TO E2.
           WRITE RR.
           CLOSE RL.
           MOVE "QQ" TO E1.
           OPEN INPUT RL.
           MOVE 3 TO RK.
           READ RL.
           DISPLAY "RL 3 [" E1 "] " E2.
           CLOSE RL.
      *> SORT: USING / GIVING, then an INPUT and OUTPUT PROCEDURE.
           OPEN OUTPUT SQ.
           MOVE "AB" TO QA.
           MOVE "K03" TO QK.
           MOVE "CDE" TO QC.
           WRITE SQR.
           MOVE "FGHIJ" TO QA.
           MOVE "K01" TO QK.
           MOVE "" TO QC.
           WRITE SQR.
           MOVE "" TO QA.
           MOVE "K02" TO QK.
           MOVE "LMNOPQRS" TO QC.
           WRITE SQR.
           CLOSE SQ.
           SORT SF ON ASCENDING KEY SK USING SQ GIVING GV.
           OPEN INPUT GV.
           MOVE "Y" TO MORE.
           PERFORM UNTIL MORE = "N"
               READ GV
                   AT END MOVE "N" TO MORE
                   NOT AT END
                       DISPLAY "GIVING " GK " [" GA "] [" GC "]"
               END-READ
           END-PERFORM.
           CLOSE GV.
           SORT SF ON DESCENDING KEY SK INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           GOBACK.
       FEED SECTION.
       FEED-PARA.
           OPEN INPUT SQ.
           MOVE "Y" TO MORE.
           PERFORM UNTIL MORE = "N"
               READ SQ
                   AT END MOVE "N" TO MORE
                   NOT AT END
                       MOVE QA TO SA
                       MOVE QK TO SK
                       MOVE QC TO SC
                       RELEASE SR
               END-READ
           END-PERFORM.
           CLOSE SQ.
       DRAIN SECTION.
       DRAIN-PARA.
           MOVE "Y" TO MORE.
           PERFORM UNTIL MORE = "N"
               RETURN SF
                   AT END MOVE "N" TO MORE
                   NOT AT END
                       DISPLAY "RETURN " SK " [" SA "] [" SC "]"
               END-RETURN
           END-PERFORM.
       END PROGRAM PB1094-ORGS.
      *>--- test
      *> id: pb1094_dynamic_length_structure_record_size
      *> rules: [GR-12.3.7.4-19]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB1094 - a record that holds a DYNAMIC LENGTH STRUCTURE
      *> member CONTAINS its length field and delimiter (ISO 12.3.7.4
      *> GR18 and GR19; docs/CONFORMANCE.md section 3 D-DL3), so every
      *> record size is counted with them: 13.18.43.4 GR8's size of a
      *> record description, the number of bytes a RECORD VARYING ...
      *> DEPENDING ON item holds (GR13 a, GR15), and the fixed length of
      *> a Format 1 file's records (GR6), whose members then each take
      *> their MAXIMUM extent (length field + the item's maximum size
      *> 8.5.1.10.1 + delimiter), the data followed by blanks.
      *> A second description of the same file reads the characters the
      *> file holds, and each character's code (FUNCTION ORD less one)
      *> is displayed.  Derived from GR18 and GR19, never read from a
      *> run.  FX is RECORD CONTAINS 20: K X(2), then D1 DELIMITED LIMIT
      *> 5 (maximum extent 5 + 1 = 6), D2 SHORT PREFIXED LIMIT 4
      *> (2 + 4 = 6), Z X(1) - 15 bytes, padded to the 20 the clause
      *> states.  Record 1 (KK, AB, CDE, Z):
      *>   75 75 | 65 66 0 32 32 32 | 0 3 67 68 69 32 | 90 | 5 x 32
      *> and record 2 (LL, ABCDEFG cut to its LIMIT 5 on the right
      *> 8.5.1.10.4, two blanks + X + a blank, Y):
      *>   76 76 | 65 66 67 68 69 0 | 0 4 32 32 88 32 | 89 | 5 x 32
      *> VF is RECORD IS VARYING FROM 5 TO 40 DEPENDING ON VLEN, 5 being
      *> the smallest record (K 2 + D1's delimiter 1 + D2's length field
      *> 2); record KK / AB / CDE is 2 + 3 + 5 = 10 bytes, which VLEN
      *> holds after the READ as well as before the WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1094-SIZE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-DELIM IS DELIMITED
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "pb1094siz.fix"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FXRAW ASSIGN TO "pb1094siz.fix"
               ORGANIZATION IS SEQUENTIAL.
           SELECT VF ASSIGN TO "pb1094siz.var"
               ORGANIZATION IS SEQUENTIAL.
           SELECT VFRAW ASSIGN TO "pb1094siz.var"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FX RECORD CONTAINS 20 CHARACTERS.
       01 FXR.
          05 K  PIC X(2).
          05 D1 PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
          05 D2 PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 4.
          05 Z  PIC X(1).
       FD FXRAW RECORD CONTAINS 20 CHARACTERS.
       01 FXRAWR PIC X(20).
       FD VF RECORD IS VARYING IN SIZE FROM 5 TO 40 CHARACTERS
           DEPENDING ON VLEN.
       01 VR.
          05 VK PIC X(2).
          05 V1 PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
          05 V2 PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 5.
       FD VFRAW RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           DEPENDING ON RLEN.
       01 VRAW PIC X(40).
       WORKING-STORAGE SECTION.
       01 VLEN PIC 9(4).
       01 RLEN PIC 9(4).
       01 I   PIC 9(4).
       01 N   PIC 999.
       01 CODE-VALUE PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FX.
           MOVE "KK" TO K.
           MOVE "AB" TO D1.
           MOVE "CDE" TO D2.
           MOVE "Z" TO Z.
           WRITE FXR.
           MOVE "LL" TO K.
           MOVE "ABCDEFG" TO D1.
           MOVE "  X " TO D2.
           MOVE "Y" TO Z.
           WRITE FXR.
           CLOSE FX.
           OPEN INPUT FXRAW.
           PERFORM 2 TIMES
               READ FXRAW
               DISPLAY "FIXED" WITH NO ADVANCING
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20
                   COMPUTE CODE-VALUE = FUNCTION ORD(FXRAWR(I:1)) - 1
                   MOVE CODE-VALUE TO N
                   DISPLAY " " N WITH NO ADVANCING
               END-PERFORM
               DISPLAY " "
           END-PERFORM.
           CLOSE FXRAW.
           MOVE "ZZ" TO K.
           MOVE "QQQQQQ" TO D1 D2.
           OPEN INPUT FX.
           READ FX.
           DISPLAY K "[" D1 "][" D2 "]" Z " " FUNCTION LENGTH(D1)
               "/" FUNCTION LENGTH(D2).
           READ FX.
           DISPLAY K "[" D1 "][" D2 "]" Z " " FUNCTION LENGTH(D1)
               "/" FUNCTION LENGTH(D2).
           CLOSE FX.
      *> RECORD IS VARYING ... DEPENDING ON.
           OPEN OUTPUT VF.
           MOVE "KK" TO VK.
           MOVE "AB" TO V1.
           MOVE "CDE" TO V2.
           MOVE 10 TO VLEN.
           WRITE VR.
           CLOSE VF.
           OPEN INPUT VFRAW.
           MOVE 40 TO RLEN.
           READ VFRAW.
           DISPLAY "VARYING " RLEN WITH NO ADVANCING.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > RLEN
               COMPUTE CODE-VALUE = FUNCTION ORD(VRAW(I:1)) - 1
               MOVE CODE-VALUE TO N
               DISPLAY " " N WITH NO ADVANCING
           END-PERFORM.
           DISPLAY " ".
           CLOSE VFRAW.
           MOVE "ZZ" TO VK.
           MOVE "QQQQQQ" TO V1 V2.
           MOVE 0 TO VLEN.
           OPEN INPUT VF.
           READ VF.
           DISPLAY VK "[" V1 "][" V2 "] " VLEN.
           CLOSE VF.
           GOBACK.
       END PROGRAM PB1094-SIZE.
