      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c01_native_ordinal_positions
      *> rules: [GR-12.3.7.4-6, DOC-A.1-8, 1985-GR-III.2-p179]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD/CHAR) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> ISO §2023:12.3.7.4 GR6 (SPECIAL-NAMES) — native ordinal positions
      *> THE RULE (A.1 item 8; documented choice: docs/CONFORMANCE.md
      *> row DOC-A.1-8, "ordinal = UTF-16 code unit + 1"):
      *>   cite.py --check 12.3.7.4 "The implementor shall define the
      *>     order of characters within the native alphanumeric coded
      *>     character set and the native national coded character set,
      *>     associating each character with an ordinal position"
      *>     -> OK §2023:12.3.7.4 GR6
      *>   cite.py --check 12.3.6.4 "When the PROGRAM COLLATING SEQUENCE
      *>     clause is not specified and the source unit is not
      *>     contained within a source unit for which a PROGRAM
      *>     COLLATING SEQUENCE clause is specified, the initial program
      *>     collating sequences are the native alphanumeric collating
      *>     sequence" -> OK §2023:12.3.6.4 GR10
      *>   cite.py --check 15.70.1 "The ORD function returns an integer
      *>     value that is the ordinal position of argument-1 in the
      *>     program collating sequence. The lowest ordinal position is
      *>     1." -> OK §2023:15.70.1
      *>   cite.py --check 15.15.4 "The returned value shall be the
      *>     character in the alphanumeric program collating sequence
      *>     having the ordinal position specified by argument-1"
      *>     -> OK §2023:15.15.4 RV1
      *> No PROGRAM COLLATING SEQUENCE is written, so ORD and CHAR see
      *> the native order directly (§2023:12.3.6.4 10).
      *> DERIVATION of every .out line:
      *>   ORD(" ")  U+0020 = 32  -> 32 + 1   -> ORD-SPACE=   33
      *>   ORD("0")  U+0030 = 48              -> ORD-ZERO=   49
      *>   ORD("A")  U+0041 = 65              -> ORD-A=   66
      *>   ORD("a")  U+0061 = 97              -> ORD-LC-A=   98
      *>   ORD("~")  U+007E = 126             -> ORD-TILDE=  127
      *>   CHAR(66)  ordinal 66 = U+0041      -> C-66=[A]
      *>   CHAR(49)  ordinal 49 = U+0030      -> C-49=[0]
      *>   ORD(CHAR(98)) round trip           -> ROUND-98=   98
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(5).
       01 C  PIC X.
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ORD(" ")
           MOVE R TO R-E
           DISPLAY "ORD-SPACE=" R-E
           COMPUTE R = FUNCTION ORD("0")
           MOVE R TO R-E
           DISPLAY "ORD-ZERO=" R-E
           COMPUTE R = FUNCTION ORD("A")
           MOVE R TO R-E
           DISPLAY "ORD-A=" R-E
           COMPUTE R = FUNCTION ORD("a")
           MOVE R TO R-E
           DISPLAY "ORD-LC-A=" R-E
           COMPUTE R = FUNCTION ORD("~")
           MOVE R TO R-E
           DISPLAY "ORD-TILDE=" R-E
           MOVE FUNCTION CHAR(66) TO C
           DISPLAY "C-66=[" C "]"
           MOVE FUNCTION CHAR(49) TO C
           DISPLAY "C-49=[" C "]"
           COMPUTE R = FUNCTION ORD(FUNCTION CHAR(98))
           MOVE R TO R-E
           DISPLAY "ROUND-98=" R-E
           EXIT PROGRAM.
       END PROGRAM L1C01A.
      *>--- test
      *> id: l1c01_native_ordinal_positions_wide
      *> rules: [GR-12.3.7.4-6, DOC-A.1-8, DOC-A.1-34, DOC-A.1-36, DOC-A.1-37, DOC-A.1-38]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.4 GR6 (SPECIAL-NAMES) — ordinals, both native sets
      *> THE RULE (A.1 item 8; documented choice: docs/CONFORMANCE.md
      *> row DOC-A.1-8, "ordinal = UTF-16 code unit + 1" in BOTH the
      *> alphanumeric and the national native sets):
      *>   cite.py --check 12.3.7.4 "The implementor shall define the
      *>     order of characters within the native alphanumeric coded
      *>     character set and the native national coded character set,
      *>     associating each character with an ordinal position"
      *>     -> OK §2023:12.3.7.4 GR6
      *>   cite.py --check 12.3.6.4 "When the PROGRAM COLLATING SEQUENCE
      *>     clause is not specified and the source unit is not
      *>     contained within a source unit for which a PROGRAM
      *>     COLLATING SEQUENCE clause is specified, the initial program
      *>     collating sequences are the native alphanumeric collating
      *>     sequence" -> OK §2023:12.3.6.4 GR10
      *>   cite.py --check 15.70.1 "The ORD function returns an integer
      *>     value that is the ordinal position of argument-1 in the
      *>     program collating sequence. The lowest ordinal position is
      *>     1." -> OK §2023:15.70.1
      *>   cite.py --check 15.15.4 "The returned value shall be the
      *>     character in the alphanumeric program collating sequence
      *>     having the ordinal position specified by argument-1"
      *>     -> OK §2023:15.15.4 RV1
      *>   cite.py --check 15.16.4 "The returned value is the character
      *>     in the national program collating sequence having the
      *>     ordinal position specified by argument-1" -> OK §2023:15.16.4 RV1
      *> 2002 dir: hex (X"") and national (N"") literals and
      *> CHAR-NATIONAL are 2002 constructs.
      *> DERIVATION of every .out line:
      *>   ORD(X"00")  U+0000, the lowest ordinal     -> ORD-X00=00001
      *>   ORD(X"FF")  the byte 0xFF is U+FFFF, the
      *>               highest native character (the
      *>               storage-byte law; kb/Work PB2919
      *>               reversed the former U+00FF)     -> ORD-XFF=65536
      *>   ORD("ÿ")    U+00FF = 255 (a character, not
      *>               a hexadecimal byte)             -> ORD-YUML=00256
      *>   ORD("€")    U+20AC = 8364 (the set is all
      *>               65,536 code units, not 256)   -> ORD-EURO=08365
      *>   ORD(N"A")   national U+0041, same numbering -> ORD-NA=00066
      *>   ORD(N"€")   national U+20AC               -> ORD-NEURO=08365
      *>   CHAR(8365) = "€"                            -> CHAR-8365=EQ
      *>   CHAR-NATIONAL(66) = N"A"                    -> CHARN-66=EQ
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ORD(X"00")
           DISPLAY "ORD-X00=" R
           COMPUTE R = FUNCTION ORD(X"FF")
           DISPLAY "ORD-XFF=" R
           COMPUTE R = FUNCTION ORD("ÿ")
           DISPLAY "ORD-YUML=" R
           COMPUTE R = FUNCTION ORD("€")
           DISPLAY "ORD-EURO=" R
           COMPUTE R = FUNCTION ORD(N"A")
           DISPLAY "ORD-NA=" R
           COMPUTE R = FUNCTION ORD(N"€")
           DISPLAY "ORD-NEURO=" R
           IF FUNCTION CHAR(8365) = "€"
               DISPLAY "CHAR-8365=EQ"
           ELSE
               DISPLAY "CHAR-8365=NE"
           END-IF
           IF FUNCTION CHAR-NATIONAL(66) = N"A"
               DISPLAY "CHARN-66=EQ"
           ELSE
               DISPLAY "CHARN-66=NE"
           END-IF
           GOBACK.
       END PROGRAM L1C01B.
      *>--- test
      *> id: pb770_alphabet_repertoire_85
      *> rules: [GR-12.3.7.4-7, 1985-SR-VI.4.5.3-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB770 - the ALPHABET literal phrase's repertoire rule holds at COBOL-85 too, and the new
      *> 12.3.7.3 SR14 a duplicate check does not reject a phrase whose characters are all distinct.
      *>
      *> ALF  IS 305 THRU 300 - 12.3.7.4 GR7 k1a makes those ordinals U+0130 and U+012B, k5 positions the
      *>      descending run at 0..5, and k3 leaves every ASCII character in native relative order six
      *>      positions higher. So "0" < "+" is FALSE (8.8.4.2.7). The pre-PB770 builder masked the ordinals
      *>      to 8 bits and reversed '+' and '0', printing ORDER=REVERSED here.
      *> FINE IS "A" ALSO "B" ALSO "C", "1" THRU "9", SPACE - A/B/C share position 0 (k6), '1'..'9' take
      *>      1..9, the space takes 10. No character is specified twice, so SR14 a is satisfied: this clause is
      *>      the POSITIVE CONTROL that the duplicate diagnostic is not rejecting every literal phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770R85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS ALF.
       SPECIAL-NAMES.
           ALPHABET ALF IS 305 THRU 300
           ALPHABET FINE IS "A" ALSO "B" ALSO "C", "1" THRU "9", SPACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-PLUS     PIC X VALUE "+".
       01 C-ZERO     PIC X VALUE "0".
       01 C-A        PIC X VALUE "A".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           IF C-ZERO < C-PLUS
               DISPLAY "ORDER=REVERSED"
           ELSE
               DISPLAY "ORDER=NATIVE"
           END-IF
           IF C-A < C-ZERO
               DISPLAY "A-BEFORE-ZERO"
           ELSE
               DISPLAY "ZERO-BEFORE-A"
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB770R85.
      *>--- test
      *> id: l1c30_thru_through_equivalent
      *> rules: [SR-12.3.7.3-12, 1985-SR-VI.4.5.3-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.3 SR12 — THROUGH and THRU are equivalent
      *>   "12) The words THROUGH and THRU are equivalent."
      *>   cite.py --check 12.3.7.3 "The words THROUGH and THRU are
      *>     equivalent." -> OK §2023:12.3.7.3 SR12
      *>   cite.py --check 12.3.7.4 "may specify characters of the
      *>     native character set in either ascending or descending
      *>     sequence" -> OK §2023:12.3.7.4 GR7 2.  (cite.py mislabels list
      *>     items, PB1554: the text is GR7 k) 5.)
      *>   cite.py --check 12.3.7.4 "Any characters of the native
      *>     collating sequence that are not specified in the literal
      *>     phrase shall assume a position" -> OK §2023:12.3.7.4 GR7 2.
      *>     (PB1554 again: the text is GR7 k) 3.)
      *>   cite.py --check 12.3.7.4 "The characters specified by the
      *>     values of the literals in this clause define the
      *>     exclusive set of characters of which class-name-1
      *>     consists." -> OK §2023:12.3.7.4 GR12
      *> Two SIBLING programs (not contained, so GR1 does not pass one
      *> unit's SPECIAL-NAMES to the other) define the SAME alphabet
      *> and class, L1C30C spelling the range THROUGH and L1C30D
      *> spelling it THRU, in both SR12 sites: the ALPHABET literal
      *> phrase and the CLASS clause. Equivalence = identical results.
      *> DERIVATION (same for both spellings; tag THROUGH / THRU):
      *>   ALPHABET AL IS "D" THROUGH "B": a DESCENDING range (GR7 k)
      *>   5.) - positions D=1 C=2 B=3; "A" is unspecified, so it
      *>   follows all three (GR7 k) 3.). Program collating sequence:
      *>     "D" < "B"  -> D-LT-B=Y  (native order would say N)
      *>   CLASS CL IS "3" THROUGH "0": GR12 - the contiguous native
      *>   characters "3" down to "0", i.e. {0,1,2,3}:
      *>     "0330" IS CL -> 0330-IN=Y ; IS NOT CL -> 0330-NOT-IN=N
      *>   Only D and B, the range's ends, have places every native set
      *>   fixes (D first, B last of the range), and only 3 and 0 are
      *>   in CL under every native set: C<B, B<A and "0124" were legs
      *>   the native order decides, removed (kb/Work PB6904 R1-4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "D" THROUGH "B"
           CLASS CL IS "3" THROUGH "0".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-B PIC X VALUE "B".
       01 W-D PIC X VALUE "D".
       01 W-X PIC X(4) VALUE "0330".
       PROCEDURE DIVISION.
       MAIN.
           IF W-D < W-B
               DISPLAY "THROUGH D-LT-B=Y"
           ELSE
               DISPLAY "THROUGH D-LT-B=N".
           IF W-X IS CL
               DISPLAY "THROUGH 0330-IN=Y"
           ELSE
               DISPLAY "THROUGH 0330-IN=N".
           IF W-X IS NOT CL
               DISPLAY "THROUGH 0330-NOT-IN=Y"
           ELSE
               DISPLAY "THROUGH 0330-NOT-IN=N".
           CALL "L1C30D".
           EXIT PROGRAM.
       END PROGRAM L1C30C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "D" THRU "B"
           CLASS CL IS "3" THRU "0".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-B PIC X VALUE "B".
       01 W-D PIC X VALUE "D".
       01 W-X PIC X(4) VALUE "0330".
       PROCEDURE DIVISION.
       MAIN.
           IF W-D < W-B
               DISPLAY "THRU D-LT-B=Y"
           ELSE
               DISPLAY "THRU D-LT-B=N".
           IF W-X IS CL
               DISPLAY "THRU 0330-IN=Y"
           ELSE
               DISPLAY "THRU 0330-IN=N".
           IF W-X IS NOT CL
               DISPLAY "THRU 0330-NOT-IN=Y"
           ELSE
               DISPLAY "THRU 0330-NOT-IN=N".
           EXIT PROGRAM.
       END PROGRAM L1C30D.
      *>--- test
      *> id: l1c30_alphabet_implied_alphanumeric
      *> rules: [SR-12.3.7.3-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.3 SR13 — no class phrase implies ALPHANUMERIC
      *>   "13) When the ALPHABET clause is specified with neither the
      *>   ALPHANUMERIC phrase nor the NATIONAL phrase, the
      *>   ALPHANUMERIC phrase is implied."
      *>   cite.py --check 12.3.7.3 "When the ALPHABET clause is
      *>     specified with neither the ALPHANUMERIC phrase nor the
      *>     NATIONAL phrase, the ALPHANUMERIC phrase is implied."
      *>     -> OK §2023:12.3.7.3 SR13
      *> The unmarked alphabet AL is used at three sites that each
      *> accept ONLY an alphanumeric alphabet and give it meaning only
      *> as one:
      *>   cite.py --check 12.3.6.3 "Alphabet-name-1 shall reference an
      *>     alphabet that defines an alphanumeric collating sequence."
      *>     -> OK §2023:12.3.6.3 SR1  (PCS FOR ALPHANUMERIC IS AL)
      *>   cite.py --check 12.3.7.3 "When the IN phrase is specified,
      *>     alphabet-name-3 shall reference an alphabet that defines
      *>     an alphanumeric character set" -> OK §2023:12.3.7.3 SR16
      *>     (SYMBOLIC CHARACTERS FOR ALPHANUMERIC ... IN AL)
      *>   cite.py --check 12.3.7.4 "the value of figurative constant
      *>     symbolic-character-1 is the representation of the coded
      *>     character at ordinal position integer-1"
      *>     -> OK §2023:12.3.7.4 GR11
      *>   cite.py --check 12.3.7.4 "The order in which the literals
      *>     appear in the ALPHABET clause specifies, in ascending
      *>     sequence, the ordinal number of the character within the
      *>     collating sequence being specified." -> OK §2023:12.3.7.4 GR7 2.
      *> GR7 a) then makes AL's sequence the ALPHANUMERIC one, so it
      *> governs alphanumeric comparisons and NOT national ones (the
      *> national program collating sequence stays native, §2023:12.3.6.4).
      *> 2002 dir: the FOR ALPHANUMERIC / FOR NATIONAL phrases and
      *> national literals enter at 2002.
      *> DERIVATION (AL IS "C" "B" "A": positions C=1 B=2 A=3):
      *>   alphanumeric "C" < "A" under AL        -> AN C-LT-A=Y
      *>   national N"C" < N"A", native order      -> NAT C-LT-A=N
      *>   SC1 = ordinal 1 of AL's coded set = "C" -> SC1=[C]
      *>   SC3 = ordinal 3 of AL's coded set = "A" -> SC3=[A]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "C" "B" "A"
           SYMBOLIC CHARACTERS FOR ALPHANUMERIC SC1 SC3 ARE 1 3 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A  PIC X VALUE "A".
       01 W-C  PIC X VALUE "C".
       01 W-NA PIC N VALUE N"A".
       01 W-NC PIC N VALUE N"C".
       PROCEDURE DIVISION.
       MAIN.
           IF W-C < W-A
               DISPLAY "AN C-LT-A=Y"
           ELSE
               DISPLAY "AN C-LT-A=N"
           END-IF
           IF W-NC < W-NA
               DISPLAY "NAT C-LT-A=Y"
           ELSE
               DISPLAY "NAT C-LT-A=N"
           END-IF
           DISPLAY "SC1=[" SC1 "]"
           DISPLAY "SC3=[" SC3 "]"
           GOBACK.
       END PROGRAM L1C30E.
      *>--- test
      *> id: l1c30_national_count_at_native_bound
      *> rules: [SR-12.3.7.3-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.3 SR14c.4 + SR17 c)5 — national count at bound
      *> THE RULES:
      *>   SR14 c)4 (ALPHABET, NATIONAL phrase): "The number of
      *>   characters specified shall not exceed the number of
      *>   characters in the native national character set."
      *>   cite.py --check 12.3.7.3 "The number of characters
      *>     specified shall not exceed the number of characters in
      *>     the native national character set." -> OK §2023:12.3.7.3 SR14
      *>   SR17 c)5 (CLASS, NATIONAL phrase): "The number of
      *>   characters specified shall not exceed the number of
      *>   characters in the native national character set or, when
      *>   the IN phrase is specified, the number of characters in the
      *>   character set referenced by alphabet-name-4."
      *>   cite.py --check 12.3.7.3 "the number of characters in the
      *>     character set referenced by alphabet-name-4."
      *>     -> OK §2023:12.3.7.3 SR17
      *>   cite.py --check 12.3.7.4 "The characters specified by the
      *>     values of the literals in this clause define the
      *>     exclusive set of characters of which class-name-1
      *>     consists." -> OK §2023:12.3.7.4 GR12
      *>   cite.py --check 12.3.7.4 "may specify characters of the
      *>     native character set in either ascending or descending
      *>     sequence" -> OK §2023:12.3.7.4 GR7 2.  (cite.py mislabels list
      *>     items, PB1554: the text is GR7 k) 5.)
      *> "Shall not EXCEED" makes EQUAL legal. The native national set
      *> is the 65,536 UTF-16 code units, ordinal n = code unit n-1
      *> (docs/CONFORMANCE.md DOC-A.1-8, §2023:12.3.7.4 GR6). Both clauses
      *> below name EXACTLY 65,536 characters - the bound - so the
      *> source is legal and must compile; a count check off by one
      *> would reject it. The over-bound side cannot be written
      *> without naming a character twice (SR14 a)) or an ordinal out
      *> of range (SR14 c)1 / SR17 c)2), so only the at-bound side of
      *> these rules is observable.
      *>   NREV = 65536 THRU 1: all 65,536 national characters in
      *>          reverse native order (GR7 k) 5. descending range):
      *>          SR14 c)4 at the bound.
      *>   NALL = CLASS ... 1 THRU 65536: SR17 c)5 native arm at the
      *>          bound. (The IN arm at the bound is held as a
      *>          suspected defect: an alphabet naming all 65,536
      *>          characters has no ordinals - see the lane report.)
      *> 2002 dir: the NATIONAL phrase, national literals and
      *> PROGRAM COLLATING SEQUENCE FOR NATIONAL enter at 2002.
      *> DERIVATION of every .out line:
      *>   N"B" (U+0042) < N"A" (U+0041) under the reversed national
      *>   PCS (§2023:12.3.6.4)                  -> NB-LT-NA=Y (native: N)
      *>   N"€A" IS NALL: U+20AC and U+0041 are both among the 65,536
      *>                                    -> EURO-A-IN-NALL=Y
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS 65536 THRU 1
           CLASS NALL FOR NATIONAL IS 1 THRU 65536.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NA PIC N VALUE N"A".
       01 W-NB PIC N VALUE N"B".
       01 W-NE PIC N(2) VALUE N"€A".
       PROCEDURE DIVISION.
       MAIN.
           IF W-NB < W-NA
               DISPLAY "NB-LT-NA=Y"
           ELSE
               DISPLAY "NB-LT-NA=N"
           END-IF
           IF W-NE IS NALL
               DISPLAY "EURO-A-IN-NALL=Y"
           ELSE
               DISPLAY "EURO-A-IN-NALL=N"
           END-IF
           GOBACK.
       END PROGRAM L1C30B.
      *>--- test
      *> id: l1c30_alphabet_count_at_native_bound
      *> rules: [SR-12.3.7.3-14, 1985-SR-VI.4.5.3-3, 1985-SR-VI.4.5.3-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.3 SR14b.4 — alphabet at the native-set count
      *> THE RULE (SR14 b), ALPHANUMERIC specified or implied):
      *>   "4. The number of characters specified shall not exceed the
      *>   number of characters in the native alphanumeric character
      *>     set."
      *>   cite.py --check 12.3.7.3 "The number of characters specified
      *>     shall not exceed the number of characters in the native
      *>     alphanumeric character set." -> OK §2023:12.3.7.3 SR14
      *>   cite.py --check 12.3.7.3 "Each numeric literal shall be an
      *>     unsigned integer and shall have a value within the range of
      *>     one through the maximum number of characters in the native
      *>     alphanumeric character set." -> OK §2023:12.3.7.3 SR14
      *>   cite.py --check 12.3.7.4 "may specify characters of the
      *>     native
      *>     character set in either ascending or descending sequence"
      *>     -> OK §2023:12.3.7.4 GR7 2.  (cite.py mislabels the list item,
      *>       PB1554;
      *>     the text is GR7 k) 5.)
      *> "Shall not EXCEED" makes EQUAL legal. The native alphanumeric
      *>   set
      *> is the 65,536 UTF-16 code units, ordinal n = code unit n-1
      *> (docs/CONFORMANCE.md DOC-A.1-8, §2023:12.3.7.4 GR6), so "65536 THRU
      *>   1"
      *> specifies exactly 65,536 characters - the bound itself. The
      *> source is legal and MUST compile; an off-by-one count check
      *> (">=" for ">") would reject it. The violating side (> 65,536)
      *> cannot be written without naming a character twice, which SR14
      *> a) already forbids, so only the at-bound side is observable.
      *> GR7 k) 5. assigns the range in DESCENDING native order:
      *>   position
      *> p holds native ordinal 65537-p, i.e. the collating sequence is
      *> the exact reverse of the native order.
      *> DERIVATION of every .out line (native codes: "0"=48 "A"=65
      *> "B"=66 "a"=97; under the reversed sequence a higher code
      *> collates LOWER):
      *>   "B" (66) < "A" (65)   -> B-LT-A=Y  (native order: N)
      *>   "a" (97) < "A" (65)   -> LA-LT-A=Y (native order: N)
      *>   "A" (65) < "0" (48)   -> A-LT-0=Y  (native order: N)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS 65536 THRU 1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-UA PIC X VALUE "A".
       01 W-UB PIC X VALUE "B".
       01 W-LA PIC X VALUE "a".
       01 W-ZR PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN.
           IF W-UB < W-UA
               DISPLAY "B-LT-A=Y"
           ELSE
               DISPLAY "B-LT-A=N".
           IF W-LA < W-UA
               DISPLAY "LA-LT-A=Y"
           ELSE
               DISPLAY "LA-LT-A=N".
           IF W-UA < W-ZR
               DISPLAY "A-LT-0=Y"
           ELSE
               DISPLAY "A-LT-0=N".
           EXIT PROGRAM.
       END PROGRAM L1C30A.
      *>--- test
      *> id: pb1557_full_alphabet_ordinals_85
      *> rules: [SR-12.3.7.3-14, GR-12.3.7.4-7, 1985-SR-VI.4.5.3-3, 1985-SR-VI.4.5.3-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB1557 - an ALPHABET literal phrase that names EVERY
      *> native character, used as the program collating sequence.
      *>
      *> ISO 12.3.7.3 SR14 b4 (cite.py --check OK 12.3.7.3 14)): "The
      *> number of characters specified shall not exceed the number of
      *> characters in the native alphanumeric character set" - EQUAL is
      *> legal. The native set is the 65,536 UTF-16 code units (D-N1),
      *> ordinal n = code unit n-1 (DOC-A.1-8), so 65536 THRU 1 names
      *> every character, descending (12.3.7.4 GR7 k5 - "may specify
      *> characters of the native character set in either ascending or
      *> descending sequence"; cite.py OK 12.3.7.4 7) 2.). GR7 k2 ("The
      *> order in which the literals appear ... specifies, in ascending
      *> sequence, the ordinal number of the character") puts native
      *> ordinal n at position 65537-n.
      *>
      *> WHY EACH LEG CAN FAIL: the binder counted the positions in a
      *> 16-bit counter, which wrapped 65,536 to 0, so the table claimed
      *> an EMPTY specified block. CHAR then read every position as an
      *> "unspecified" one and SYMBOLIC CHARACTERS ... IN found no
      *> ordinal at all. Before the fix this program was REJECTED
      *> (COBOL1670 on the SYMBOLIC CHARACTERS clause); without that
      *> clause it ran and printed CHAR-65471=" " and RT66=65504.
      *>
      *>   ORD("A")   (15.70.1 - "the ordinal position of argument-1 in
      *>              the program collating sequence"): "A" = native
      *>              ordinal 66 -> 65537-66           -> ORD-A=65471
      *>   CHAR(65471) (15.15.4 1) - "the character ... having the
      *>              ordinal position specified")      -> CHAR-65471=A
      *>   ORD(CHAR(66)) - the round trip              -> RT66=   66
      *>   S66 IS 66 IN AREV (12.3.7.4 GR11 b - "the coded character at
      *>              ordinal position integer-1" of AREV's set, whose
      *>              ordinals are its collating positions, DOC-A.1-186):
      *>              native ordinal 65471 (U+FFBE); its position under
      *>              AREV is 66                         -> ORD-S66=   66
      *>   "B" < "A" under AREV (8.8.4.2.7), native says N -> B-LT-A=Y
      *>   HIGH-VALUE (12.3.7.4 GR8 - "The character that has the highest
      *>              ordinal position in the program collating sequence")
      *>              = U+0000, the last position        -> ORD-HV=65536
      *>   LOW-VALUE (GR9) = U+FFFF, position 1         -> ORD-LV=    1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1557F85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AREV.
       SPECIAL-NAMES.
           ALPHABET AREV IS 65536 THRU 1
           SYMBOLIC CHARACTERS S66 IS 66 IN AREV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9(5).
       01 W    PIC X.
       01 W-A  PIC X VALUE "A".
       01 W-B  PIC X VALUE "B".
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ORD("A")
           MOVE R TO R-E
           DISPLAY "ORD-A=" R-E
           MOVE FUNCTION CHAR(65471) TO W
           DISPLAY "CHAR-65471=" W
           COMPUTE R = FUNCTION ORD(FUNCTION CHAR(66))
           MOVE R TO R-E
           DISPLAY "RT66=" R-E
           MOVE S66 TO W
           COMPUTE R = FUNCTION ORD(W)
           MOVE R TO R-E
           DISPLAY "ORD-S66=" R-E
           IF W-B < W-A
               DISPLAY "B-LT-A=Y"
           ELSE
               DISPLAY "B-LT-A=N"
           END-IF
           MOVE HIGH-VALUE TO W
           COMPUTE R = FUNCTION ORD(W)
           MOVE R TO R-E
           DISPLAY "ORD-HV=" R-E
           MOVE LOW-VALUE TO W
           COMPUTE R = FUNCTION ORD(W)
           MOVE R TO R-E
           DISPLAY "ORD-LV=" R-E
           EXIT PROGRAM.
       END PROGRAM PB1557F85.
      *>--- test
      *> id: pb793_code_name_alphabets_85
      *> rules: [SR-12.3.7.3-15, GR-12.3.7.4-7, DOC-A.1-183, DOC-A.1-184, 1985-SR-VI.4.5.3-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO 12.3.7.3 SR15 / 12.3.7.4 GR7 i AT COBOL-85. The ALPHABET clause's code-name operand is not a
      *> post-85 feature - it is the "implementor-name" alternative the 1985 standard already spelled - so
      *> the code-name set kb/Work PB793 decided (ASCII and EBCDIC) is available in EVERY edition and this
      *> golden is the 85 half of the four-edition claim. Nothing here is later than 85: no intrinsic
      *> function, no in-line PERFORM, no explicit scope terminator on a relation.
      *>
      *> EXPECTED VALUES, from the same two determinations the 2023 golden derives (CONFORMANCE.md
      *> DOC-A.1-183): under the EBCDIC (CCSID 37) collating sequence "a" is at X'81', "A" at X'C1' and "0"
      *> at X'F0', so "a" < "A" and "A" < "0" - both the reverse of the native answer. A-ASC is declared and
      *> referenced as the SORT-free control: 12.3.7.4 GR7 c's ISO/IEC 646 IRV order IS the native order, so
      *> a PROGRAM COLLATING SEQUENCE naming it must leave "A" < "0" FALSE, which the second (sibling, not
      *> contained - 12.3.7.4 GR1 would otherwise pass the containing unit's SPECIAL-NAMES down) unit shows.
      *> Each relation compares a data item holding the left character with a literal: a relation condition
      *> must reference a variable (§1985:VI.6.3.1.1 p3), and the item compares under the same program
      *> collating sequence as a literal would (kb/Work PB6844).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB793CN85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XCOMP PROGRAM COLLATING SEQUENCE IS A-EBC.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-LA PIC X VALUE "a".
       01 W-UA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-85.
           IF W-LA < "A"
               DISPLAY "EBC a-LT-A=Y"
           ELSE
               DISPLAY "EBC a-LT-A=N".
           IF W-UA < "0"
               DISPLAY "EBC A-LT-0=Y"
           ELSE
               DISPLAY "EBC A-LT-0=N".
           CALL "PB793CN85ASC".
           EXIT PROGRAM.
       END PROGRAM PB793CN85.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB793CN85ASC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XCOMP PROGRAM COLLATING SEQUENCE IS A-ASC.
       SPECIAL-NAMES.
           ALPHABET A-ASC IS ASCII.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-LA PIC X VALUE "a".
       01 W-UA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-ASC.
           IF W-LA < "A"
               DISPLAY "ASC a-LT-A=Y"
           ELSE
               DISPLAY "ASC a-LT-A=N".
           IF W-UA < "0"
               DISPLAY "ASC A-LT-0=Y"
           ELSE
               DISPLAY "ASC A-LT-0=N".
           EXIT PROGRAM.
       END PROGRAM PB793CN85ASC.
      *>--- test
      *> id: pb1557-symbolic-ordinal-too-long
      *> rules: [SR-12.3.7.3-16]
      *> portable: unverified
      *>---
      *> ISO 12.3.7.3 SR16 e2 (cite.py --check 12.3.7.3 "When the IN
      *> phrase is not specified, the ordinal position specified by
      *> integer-1 shall exist in the native alphanumeric character set"
      *> -> OK 12.3.7.3 16)). The native set has 65,536 characters, so
      *> ordinal 12345678901 does not exist in it.
      *>
      *> kb/Work PB1557's sibling: the binder read integer-1 with
      *> int.TryParse and SILENTLY SKIPPED the pair when that failed -
      *> an ordinal too long for a 32-bit int bound nothing and drew no
      *> diagnostic, so this program compiled. The .err pins the rule's
      *> own diagnostic on the clause, not a later "not defined".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1557SYMLONG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS S1 IS 12345678901.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
      *>--- test
      *> id: pb110-symbolic-sr16
      *> rules: [SR-12.3.7.3-16, GR-12.3.7.4-11]
      *> portable: unverified
      *>---
      *> ISO 12.3.7.3 SR16 c: "There shall be a one-to-one correspondence between occurrences of
      *> symbolic-character-1 and occurrences of integer-1" - two names against one integer is COBOL1670
      *> (kb/Work PB110; the clause was accepted-inert before it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110S16.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS S3 S4 ARE 7.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb791-currency-figurative-literal-7-bare
      *> rules: [SR-12.3.7.3-18]
      *> portable: unverified
      *>---
      *> kb/Work PB791 - ISO 12.3.7.3 SR18: "Literal-7 shall be an alphanumeric or national literal that is not a
      *> figurative constant" (cite.py --check 12.3.7.3 "Literal-7 shall be an alphanumeric or national literal that
      *> is not a figurative constant"). SPACE is a figurative constant, so the clause is refused UNDER SR18. It used
      *> to draw SR22's one-character rule, a message false about the source (LiteralCharsOf decoded the word SPACE
      *> as its own five-letter spelling).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB791A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS SPACE.
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
