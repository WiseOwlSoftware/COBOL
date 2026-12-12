*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb770-alphabet-noninteger-literal
*> rules: [SR-12.3.7.3-14]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR14 b2: "Each noninteger literal shall be an alphanumeric literal." 1.5 is a noninteger
      *> NUMERIC literal, so it is neither the b1 ordinal nor a b2 alphanumeric literal. Accepted silently
      *> before kb/Work PB770 - the alphanumeric arm implemented none of the b-series.
     
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETNONINTE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS 1.5 ALSO 4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb770-alphabet-ordinal-out-of-range
*> rules: [SR-12.3.7.3-14]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR14 b1: "Each numeric literal shall be an unsigned integer and shall have a value within
      *> the range of one through the maximum number of characters in the native alphanumeric character set."
      *> Ordinals are 1-based, so 0 is outside it.
      *>
      *> The .err pins the CONSTRUCT as well as the code. This check DID fire before kb/Work PB770 - through
      *> the CLASS clause's helper, so it reported `COBOL1671: CLASS : the ordinal 0 ... 12.3.7.3 SR17 b2`
      *> on a program that has no CLASS clause and under a rule about a different construct. A golden that
      *> only asserted "it is rejected" would have called that green.
     
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETORDINAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS 0 THRU 5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb770-alphabet-syn-definition-1849
*> rules: [SR-12.3.7.3-14]
*> portable: unverified
*>---
      *> The GnuCOBOL testsuite's syn_definition.at:1849 ("ALPHABET definition"), which expects a rejection
      *> naming the duplicate characters x'00', A and B. It is genuinely illegal under ISO 12.3.7.3 SR14 a:
      *> in TESTME, x'00' is specified by `x'00' thru x'05'` and again by `ALSO x'00'`, and x'41'/x'42' are
      *> 'A'/'B', already inside `'A' THROUGH 'Z'`.
      *>
      *> ⛔ This case is here because a REJECTION IS NOT EVIDENCE OF THE RIGHT REJECTION. The differential
      *> baseline read AGREE_REJECT for years while we were rejecting it for the WRONG reason - the missing
      *> optional word IS on the second clause (12.3.7.2 rules neither IS nor FOR; 5.2.3). When 9ed10b9d
      *> correctly restored that optional word the row flipped to WE_ACCEPT_THEY_REJECT and exposed the
      *> under-rejection the coincidental agreement had been hiding. The second ALPHABET clause below keeps
      *> the IS omitted deliberately, so this golden re-pins BOTH facts at once.
     
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETSYNDEFI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET TESTME IS
                    "A" THROUGH "Z", X"00" THRU X"05";
                    X"41" ALSO X"42", ALSO X"00", X"C1" ALSO X"C2"
           ALPHABET FINE
                    "A" ALSO "B" ALSO "C" ALSO "d" ALSO "e" ALSO "f",
                    "g" ALSO "G", "1" THRU "9", X"00".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: l1c30_full_alphabet_in_ordinals
*> rules: [SR-12.3.7.3-14, SR-12.3.7.3-17]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR17 c5 / SR16 f1 IN arm - the ordinals of an
      *> alphabet that names ALL 65,536 native national characters
      *> (kb/Work PB1557; golden-lane-2 misc-p30; SR17 c) 5., in row
      *> SR-12.3.7.3-17 since kb/Work PB55).
      *>
      *> An ALPHABET whose literal phrase names every native character
      *> is legal: SR14 c4 says the count "shall not exceed" the native
      *> count, so EQUAL is legal (cite.py --check 12.3.7.3 "The number
      *> of characters specified shall not exceed the number of
      *> characters in the native national character set" -> OK
      *> 12.3.7.3 14)). Its coded character set then has 65,536
      *> ordinals, each naming the character at that collating position
      *> (GR7 k2; DOC-A.1-186):
      *>   cite.py --check 12.3.7.3 "the number of characters in the
      *>     character set referenced by alphabet-name-4."
      *>     -> OK 12.3.7.3 17)
      *>   cite.py --check 12.3.7.3 "the ordinal position specified by
      *>     integer-1 shall exist in that character set"
      *>     -> OK 12.3.7.3 16)
      *>   cite.py --check 12.3.7.4 "The order in which the literals
      *>     appear in the ALPHABET clause specifies, in ascending
      *>     sequence, the ordinal number of the character within the
      *>     collating sequence being specified." -> OK 12.3.7.4 7) 2.
      *>
      *> WHY IT CAN FAIL: the binder counted the alphabet's positions in
      *> a 16-bit counter that wrapped 65,536 to 0, so every ordinal of
      *> NREV "did not exist" - the CLASS clause drew COBOL1671 and the
      *> SYMBOLIC CHARACTERS clause COBOL1670 on legal source.
      *>
      *> DERIVATION: NREV = 65536 THRU 1, so ordinal 1 of NREV is U+FFFF
      *> and ordinal 65536 is U+0000; GR12's THROUGH takes the contiguous
      *> native characters between them = every character, so N"(EURO)A"
      *> IS NIN -> EURO-A-IN-NIN=Y. SYMBOLIC CHARACTERS S66 IS 66 IN NREV
      *> names the character at position 66 = native ordinal 65537-66 =
      *> 65471 = U+FFBE; FUNCTION ORD of it under the NREV national PCS
      *> is its position (15.70.1) -> ORD-S66=00066. N"B" < N"A" under
      *> NREV (8.8.4.2.9; native says N) -> NB-LT-NA=Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS 65536 THRU 1
           CLASS NIN FOR NATIONAL IS 1 THRU 65536 IN NREV
           SYMBOLIC CHARACTERS FOR NATIONAL S66 IS 66 IN NREV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NE PIC N(2) VALUE N"€A".
       01 W-N  PIC N.
       01 W-NA PIC N VALUE N"A".
       01 W-NB PIC N VALUE N"B".
       01 R    PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           IF W-NE IS NIN
               DISPLAY "EURO-A-IN-NIN=Y"
           ELSE
               DISPLAY "EURO-A-IN-NIN=N"
           END-IF
           MOVE S66 TO W-N
           COMPUTE R = FUNCTION ORD(W-N)
           DISPLAY "ORD-S66=" R
           IF W-NB < W-NA
               DISPLAY "NB-LT-NA=Y"
           ELSE
               DISPLAY "NB-LT-NA=N"
           END-IF
           GOBACK.
END PROGRAM L1C30H.
*>--- test
*> id: pb770-alphabet-unsupported-code-name
*> rules: [SR-12.3.7.3-15, DOC-A.1-184]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR15: "The implementor shall specify the names supported for code-name-1 and code-name-2
      *> in the ALPHABET clause, if any." The set is not empty any more - owner decision kb/Work PB793 added
      *> ASCII and EBCDIC as code-name-1 - so this golden names a code-name that is NOT in it. FIELDATA is a
      *> real historical coded character set (the 6-bit UNIVAC/military code) and exactly the kind of spelling
      *> another vendor might support; here it is a source error, and the diagnostic names the supported set.
      *>
      *> An unsupported code-name used to be reinterpreted as a LITERAL PHRASE SPELLING OUT ITS OWN LETTERS:
      *> the alphabet's first four positions became F, I, E, L, and every downstream reference read that
      *> (kb/Work PB770 leg e). A bare word is not a literal at all (SR14 b2), so the literal-phrase reading was
      *> never available to fall back on. CONFORMANCE.md DOC-A.1-184 carries the statement of the supported set.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETUNSUPPO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-FLD IS FIELDATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb793_code_name_alphabets
*> rules: [SR-12.3.7.3-15, GR-12.3.7.4-7, DOC-A.1-183, DOC-A.1-184]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR15 - "The implementor shall specify the names supported for code-name-1 and
      *> code-name-2 in the ALPHABET clause, if any." Owner decision kb/Work PB793: the code-name-1 set is
      *> ASCII and EBCDIC (the code-name-2 set stays empty). 12.3.7.4 Table 6 gives code-name-1 a Y in BOTH
      *> columns, and 12.3.7.4 GR7 i states what the implementor then owes - "the ordinal number of each
      *> character for use when code-name-1 references a coded character set and the collating position of
      *> each character for use when code-name-1 references a collating sequence ... the correspondence
      *> between characters of the alphanumeric coded character set specified by code-name-1 and the
      *> characters of the native alphanumeric coded character set". This program pins BOTH columns.
      *>
      *> THE DETERMINATIONS (CONFORMANCE.md DOC-A.1-183 / DOC-A.1-184 carry them in full):
      *>   ASCII  = ISO/IEC 646 IRV, 128 characters, ordinal n = native character n-1, native order.
      *>            The same set and sequence 12.3.7.4 GR7 c gives STANDARD-1.
      *>   EBCDIC = IBM CCSID 37, 256 characters; ordinal n is the native character code unit n-1 of that
      *>            page spells; the collating position of a native character IS its CCSID 37 code unit;
      *>            every native character the page does not spell follows, in native relative order.
      *>
      *> EXPECTED VALUES, ALL DERIVED FROM THOSE TWO DETERMINATIONS AND NOTHING ELSE:
      *>   SYMBOLIC Z-EBC IS 241 IN A-EBC - GR11 b: "the value of figurative constant symbolic-character-1
      *>     is the representation of the coded character at ordinal position integer-1 ... in the character
      *>     set referenced by alphabet-name-3". Ordinal 241 = CCSID 37 code unit 240 = X'F0' = DIGIT ZERO,
      *>     whose native correspondence is "0".
      *>   SYMBOLIC Z-ASC IS 66 IN A-ASC - ordinal 66 = native character U+0041 = "A".
      *>   FUNCTION ORD - 15.70.4 r1: "the ordinal position of argument-1 in the current alphanumeric
      *>     program collating sequence" (1-based). Under A-EBC, "A" is at CCSID 37 code unit X'C1' = 193,
      *>     so ORD("A") = 194; "0" is at X'F0' = 240, so ORD("0") = 241; "a" is at X'81' = 129, so 130.
      *>   FUNCTION CHAR - 15.15.4 r1: "the character in the alphanumeric program collating sequence having
      *>     the ordinal position specified by argument-1". CHAR(241) = position 240 = "0".
      *>   The relations - 8.8.4.2.7 compares "with respect to the collating sequence of characters
      *>     specified for the current alphanumeric program collating sequence". EBCDIC puts the lowercase
      *>     letters BELOW the uppercase and both BELOW the digits, which is the reverse of the native
      *>     (ASCII-coincident) order on the second pair: "a" < "A" is TRUE and "A" < "0" is TRUE, where
      *>     natively "a" < "A" is FALSE and "A" < "0" is FALSE. A compiler that ignored the code-name and
      *>     left the sequence native would answer N to both.
      *>   The SORT - 14.9.40.4 GR5 a: the statement's COLLATING SEQUENCE phrase applies to keys of class
      *>     alphabetic and alphanumeric. The released keys are "0", "A" and "a": native order 0 A a,
      *>     EBCDIC order a A 0. THIS PROGRAM DECLARES NO PROGRAM COLLATING SEQUENCE for the SORT leg to
      *>     inherit from - it is a separate source unit - so leg S1 (no phrase, GR5 b, native) and leg S2
      *>     (the phrase) differ only in the phrase, and each is evidence about the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB793CODENAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS A-EBC.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET A-ASC IS ASCII
           SYMBOLIC Z-EBC IS 241 IN A-EBC
           SYMBOLIC Z-ASC IS  66 IN A-ASC
           .
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1        PIC X.
       01 C2        PIC X.
       01 N1        PIC 999.
       PROCEDURE DIVISION.
           MOVE Z-EBC TO C1
           MOVE Z-ASC TO C2
           DISPLAY "SYMB=[" C1 C2 "]"
           COMPUTE N1 = FUNCTION ORD("A")
           DISPLAY "ORD-A=" N1
           COMPUTE N1 = FUNCTION ORD("0")
           DISPLAY "ORD-0=" N1
           COMPUTE N1 = FUNCTION ORD("a")
           DISPLAY "ORD-a=" N1
           DISPLAY "CHAR241=[" FUNCTION CHAR(241) "]"
           IF "a" < "A" DISPLAY "a-LT-A=Y" ELSE DISPLAY "a-LT-A=N" END-IF
           IF "A" < "0" DISPLAY "A-LT-0=Y" ELSE DISPLAY "A-LT-0=N" END-IF
           CALL "PB793CODENAMESORT"
           GOBACK.
       END PROGRAM PB793CODENAME.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB793CODENAMESORT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb793sort.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR.
          05 SK  PIC X(1).
          05 SP  PIC X(2).
       WORKING-STORAGE SECTION.
       01 DONE-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "S1 NATIVE"
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "S2 EBCDIC"
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS S-EBC
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           GOBACK.
       FEED.
           MOVE "0" TO SK. MOVE "d0" TO SP.
           RELEASE SR.
           MOVE "A" TO SK. MOVE "uA" TO SP.
           RELEASE SR.
           MOVE "a" TO SK. MOVE "la" TO SP.
           RELEASE SR.
       DRAIN.
           MOVE "N" TO DONE-FLAG.
           PERFORM UNTIL DONE-FLAG = "Y"
               RETURN SF RECORD
                   AT END MOVE "Y" TO DONE-FLAG
                   NOT AT END DISPLAY "  " SP
               END-RETURN
           END-PERFORM.
       END PROGRAM PB793CODENAMESORT.
*>--- test
*> id: pb1091-symbolic-national-ordinal-beyond-int32
*> rules: [SR-12.3.7.3-16]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR16 f2 (cite.py --check 12.3.7.3 "When the IN phrase is not
      *> specified, the ordinal position specified by integer-1 shall exist in the
      *> native national character set" -> OK 12.3.7.3 16) 2.). The native
      *> national set has 65,536 characters, so ordinal 4294967297 does not exist
      *> in it.
      *>
      *> kb/Work PB1091: the FOR NATIONAL arm of the silent skip. The binder read
      *> integer-1 with int.TryParse and `continue`d past the pair when that failed,
      *> so an ordinal beyond a 32-bit int bound NOTHING and drew no diagnostic;
      *> a later reference then said the name was "not defined". The ordinal now
      *> has one reader, which saturates, and the rule's own diagnostic names the
      *> clause. (The alphanumeric arm is pb1557-symbolic-ordinal-too-long.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1091SYMNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS FOR NATIONAL SN IS 4294967297.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb4108-symbolic-clause-count-mismatch
*> rules: [SR-12.3.7.3-16]
*> portable: unverified
*>---
*> kb/Work PB4108 - ISO 12.3.7.3 SR16 c): "There shall be a one-to-one correspondence between occurrences of
*>   symbolic-character-1 and occurrences of integer-1." Three names against two ordinals (the literal 66 and the
*>   constant-name K2, each one integer-1 occurrence, 5.5 1) and 13.10.3 SR2) is refused whatever the order of the
*>   ordinals: a literal then a constant must count as two, exactly as a constant then a literal does.
*>   cite.py: OK  12.3.7.3 16) c)  (Syntax rules)
*>   cite.py: OK  13.10.3 2)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4108N.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SC1 SC2 SC3 ARE 66 K2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  K2 CONSTANT AS 67.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SC1
    STOP RUN.
*>--- test
*> id: pb4108-symbolic-leading-constant-before-names
*> rules: [SR-12.3.7.3-16]
*> portable: unverified
*>---
*> kb/Work PB4108 review R1-1 - ISO 12.3.7.2 general format: every repetition of {symbolic-character-1}...
*>   [IS|ARE] {integer-1}... names its symbolic-character-1 BEFORE its integer-1. `K1 SC1 SC2 66` opens with an
*>   integer constant-name (13.10.3 SR2), so no symbolic-character-1 precedes it: the totals balance (two names,
*>   two ordinals) but the clause is not the format, and SC1 shall not be paired with K1.
*>   cite.py: OK  12.3.7.2  (General format)
*>   cite.py: OK  12.3.7.3 16) c)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4108L.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS K1 SC1 SC2 66.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  K1 CONSTANT AS 65.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SC1 SC2
    STOP RUN.
*>--- test
*> id: pb4108-symbolic-trailing-name-without-ordinal
*> rules: [SR-12.3.7.3-16]
*> portable: unverified
*>---
*> kb/Work PB4108 review R1-1 - ISO 12.3.7.2 general format: the SYMBOLIC CHARACTERS clause repeats the group
*>   {symbolic-character-1}... [IS|ARE] {integer-1}..., so every repetition carries at least one integer-1 AFTER its
*>   names. `SC1 66 67 SC2` writes SC2 after every ordinal, so its group has no integer-1: the totals balance (two
*>   names, two ordinals) but the clause is not the format, and SC2 shall not be paired with 67.
*>   cite.py: OK  12.3.7.2  (General format)
*>   cite.py: OK  12.3.7.3 16) c)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4108T.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SC1 66 67 SC2.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SC1 SC2
    STOP RUN.
*>--- test
*> id: pb110-symbolic-locale-alphabet
*> rules: [SR-12.3.7.3-16, GR-12.3.7.4-11]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR16 g: "Alphabet-name-3 shall not reference an alphabet specified with the LOCALE phrase."
      *> A LOCALE alphabet defines a collating sequence, not a coded character set (12.3.7.4 GR7 Table 6) - the same
      *> COBOL1669 the class condition's SR2 draws, through the ONE resolver (kb/Work PB110).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110SLA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE
           SYMBOLIC CHARACTERS S1 IS 5 IN LOC.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb4108-symbolic-literal-then-constant-ordinals
*> rules: [SR-12.3.7.3-16, GR-12.3.7.4-11]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB4108 - the pairing of SYMBOLIC CHARACTERS names with ordinals does not depend on the SPELLING of the
*>   ordinals. ISO 12.3.7.2 prints the clause as { {symbolic-character-1}... [IS|ARE] {integer-1}... }... and
*>   12.3.7.3 SR16 b) pairs "by position in the SYMBOLIC CHARACTERS clause": "The first symbolic-character-1 is
*>   paired with the first integer-1; the second symbolic-character-1 is paired with the second integer-1; and so
*>   on", c) requires a one-to-one correspondence between their occurrences. 5.5 1) makes integer-1 a fixed-point
*>   integer literal and 13.10.3 SR2 lets an integer constant-name stand where a format specifies one, so a literal
*>   ordinal may precede a constant-name ordinal (K2) in one group, and a group of ordinals may be a different
*>   length from the group of names before it, since only the clause's totals are paired.
*>   cite.py: OK  12.3.7.3 16) b)  (Syntax rules)
*>   cite.py: OK  12.3.7.3 16) c)  (Syntax rules)
*>   cite.py: OK  5.5 1)  (Integer operands)
*>   cite.py: OK  13.10.3 2)  (Syntax rules)
*> The native character set of this compiler is the UTF-16 code-unit order (12.3.7.4 GR6, implementor-defined), so
*> ordinal n is the character whose code is n - 1: 66 -> 'A', 67 -> 'B', ... (12.3.7.4 GR11 b).
*>   SC1 SC2 ARE 66 K2          -> A B       (literal, then constant; K2 = 67)
*>   SC3 SC4 SC5 68 K3 71       -> C D F     (literal, constant, literal; K3 = 69; no IS/ARE)
*>   SC6 SC7 72 SC8 73 74       -> G H I     (groups of 2 names / 1 ordinal and 1 name / 2 ordinals: 3 against 3)
*>   SC9 SCA IS 75 K4           -> J K       (IS; K4 = 76)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4108P.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SC1 SC2 ARE 66 K2
    SYMBOLIC CHARACTERS SC3 SC4 SC5 68 K3 71
    SYMBOLIC CHARACTERS SC6 SC7 72 SC8 73 74
    SYMBOLIC CHARACTERS SC9 SCA IS 75 K4.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  K2 CONSTANT AS 67.
01  K3 CONSTANT AS 69.
01  K4 CONSTANT AS 76.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SC1 SC2
    DISPLAY SC3 SC4 SC5
    DISPLAY SC6 SC7 SC8
    DISPLAY SC9 SCA
    GOBACK.
END PROGRAM PB4108P.
