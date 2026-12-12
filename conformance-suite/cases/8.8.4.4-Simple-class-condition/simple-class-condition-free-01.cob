*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb225-float-class-below-2014
*> rules: [FMT-8.8.4.4.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.8.4.4.2's FLOAT-INFINITY alternative is a COBOL-2014 facility: 8.9 reserves the word
      *> only from 2014 (reserved-words.json r2002 false; Annex E, the 2014-to-2023 change list, does not name
      *> it), so below 2014 `IF X IS FLOAT-INFINITY` can only be the class-name-1 alternative - and with no
      *> SPECIAL-NAMES CLASS of that name the word identifies no resource (8.4.2.1), COBOL1639. The 2002
      *> positive twin, which DOES declare the class, is 2002/pb225_float_class_words_are_user_words
      *> (kb/Work PB225).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB225BELOW2014.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X1 IS FLOAT-INFINITY DISPLAY "INF" END-IF
           STOP RUN.
*>--- test
*> id: pb225_float_class_words_are_user_words
*> rules: [FMT-8.8.4.4.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.8.4.4.2 offers seven numeric-content class alternatives from COBOL-2014 (kb/Work PB225);
      *> 8.9 reserves their words only from 2014 (Annex E, the 2014-to-2023 change list, names none of them, and
      *> tests/version-matrix/reserved-words.json carries r2002 false / r2014 true). So at COBOL-2002 each word is
      *> an ordinary user-defined word: here a SPECIAL-NAMES class-name (12.3.7), and `IF X IS FLOAT-INFINITY`
      *> is the class-name-1 alternative, true when X consists only of that class's characters (8.8.4.4.4 GR3 f).
      *> FLOAT-NOT-A-NUMBER-QUIET is the word with a lexer token of its own since PB225 - it must stay a user word
      *> below 2014 exactly as its six siblings do. The 2014 twin is 2014/pb225_float_class_conditions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB225USERCLASS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS FLOAT-INFINITY IS "I"
           CLASS FLOAT-NOT-A-NUMBER-QUIET IS "Q"
           CLASS NEAREST-TO-ZERO IS "0".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "III".
       01 Y PIC X(2) VALUE "QZ".
       01 Z PIC X(2) VALUE "00".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X IS FLOAT-INFINITY DISPLAY "X-INF=Y" ELSE DISPLAY "X-INF=N" END-IF
           IF Y IS FLOAT-NOT-A-NUMBER-QUIET DISPLAY "Y-Q=Y" ELSE DISPLAY "Y-Q=N" END-IF
           IF Z IS NEAREST-TO-ZERO DISPLAY "Z-0=Y" ELSE DISPLAY "Z-0=N" END-IF
           GOBACK.
END PROGRAM PB225USERCLASS.
*>--- test
*> id: pb1466_national_numeric_class_image
*> rules: [GR-8.8.4.4.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 8.8.4.4.4 GR3 n) 1. (kb/Work PB1466, national arm): an item of category numeric is NUMERIC
      *> only when its content "consists entirely of a valid representation for the usage", and a USAGE NATIONAL
      *> numeric item's valid representation is the national digits. Content reaches such an item through a
      *> character channel - a group MOVE "without consideration for the individual elementary or group items"
      *> (14.9.25.4 GR4) - so the item stores its storage image and the class test reads THAT.
      *> WHY EACH LINE CAN FAIL (a decoded native carrier folds the test to TRUE):
      *>   N1-F   N"AB1" moved to a national group: the leaf holds letters, not digits.
      *>   N2-T   N"123": national digits.
      *>   X[AB] N[042] S[007-] P[005]  a group MOVE across alphanumeric, national numeric, signed national numeric and
      *>          packed leaves arrives whole - no leaf is displaced or lost.
      *>   N3-T   the moved national numeric content is numeric.
      *>   N4-F   MOVE SPACES to the alphanumeric group that holds the leaf: spaces are not national digits.
      *>   A[008] T[00008]  the promoted leaf still takes part in arithmetic and in a MOVE to a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1466NATNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 GROUP-USAGE NATIONAL.
          05 G1N PIC 9(3) USAGE NATIONAL.
       01 G4.
          05 G4X PIC X(2) VALUE "AB".
          05 G4N PIC 9(3) USAGE NATIONAL VALUE 42.
          05 G4S PIC S9(3) USAGE NATIONAL SIGN IS TRAILING SEPARATE
                VALUE -7.
          05 G4P PIC 9(3) PACKED-DECIMAL VALUE 5.
       01 G5.
          05 G5X PIC X(2).
          05 G5N PIC 9(3) USAGE NATIONAL.
          05 G5S PIC S9(3) USAGE NATIONAL SIGN IS TRAILING SEPARATE.
          05 G5P PIC 9(3) PACKED-DECIMAL.
       01 TOT PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"AB1" TO G1
           IF G1N IS NUMERIC DISPLAY "N1-T" ELSE DISPLAY "N1-F" END-IF
           MOVE N"123" TO G1
           IF G1N IS NUMERIC DISPLAY "N2-T" ELSE DISPLAY "N2-F" END-IF
           MOVE G4 TO G5
           DISPLAY "X[" G5X "] N[" G5N "] S[" G5S "] P[" G5P "]"
           IF G5N IS NUMERIC DISPLAY "N3-T" ELSE DISPLAY "N3-F" END-IF
           MOVE SPACES TO G4
           IF G4N IS NUMERIC DISPLAY "N4-T" ELSE DISPLAY "N4-F" END-IF
           MOVE 7 TO G5N
           ADD 1 TO G5N
           DISPLAY "A[" G5N "]"
           MOVE G5N TO TOT
           DISPLAY "T[" TOT "]"
           GOBACK.
END PROGRAM PB1466NATNUM.
*>--- test
*> id: pb1466_numeric_class_stored_image
*> rules: [GR-8.8.4.4.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1466 - the NUMERIC class condition over a BINARY / PACKED-DECIMAL item whose
      *> content arrived through a CHARACTER channel. ISO 1989:2023 8.8.4.4.4 GR3 n) 1. c.: "the
      *> condition is true if the content of the data item referenced by identifier-1 consists
      *> entirely of a valid representation for the usage and, if a PICTURE clause is specified,
      *> the numeric value is within the range of values implied by the PICTURE clause." A group
      *> MOVE fills the group "without consideration for the individual elementary or group items"
      *> (14.9.25.4 GR4), and a READ and a BY REFERENCE crossing deliver bytes the same way, so the
      *> leaf can hold anything - which is the case this rule exists for (validating a packed
      *> field after a READ). Before the fix each leaf's native carrier held a DECODED value and the
      *> test was folded to the constant TRUE, so every leg below printed T.
      *> Expected values, derived (packed: every digit nibble 0-9 and a trailing SIGN nibble A-F;
      *> binary: the value within 0 .. 10**digits - 1):
      *>  GRP-PK-BAD  X"ABCD" - digit nibbles A,B,C are not digits           F
      *>  GRP-PK-OK   X"123F" - digits 1,2,3 and sign nibble F               T
      *>  GRP-BN-BAD  X"2710" = 10000, outside PIC 9(4)'s 0..9999            F
      *>  GRP-BN-OK   X"0063" = 99                                           T
      *>  READ-PK-BAD / READ-PK-OK - the same two packed images, READ from a record   F / T
      *>  REF-PK-BAD  X"ABCD" passed BY REFERENCE to a PACKED-DECIMAL formal    F
      *>  ARITH       the image-stored leaves still compute: 12 + 5 = 17 and NUMERIC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1466SIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1466-packed.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 FR.
          05 FP PIC 9(3) USAGE PACKED-DECIMAL.
       WORKING-STORAGE SECTION.
       01 GP. 05 GPK PIC 9(3) USAGE PACKED-DECIMAL.
       01 GB. 05 GBN PIC 9(4) USAGE BINARY.
       01 BAD-PK PIC X(2) VALUE X"ABCD".
       01 OK-PK PIC X(2) VALUE X"123F".
       PROCEDURE DIVISION.
           MOVE X"ABCD" TO GP
           IF GPK IS NUMERIC
               DISPLAY "GRP-PK-BAD T" ELSE DISPLAY "GRP-PK-BAD F" END-IF
           MOVE X"123F" TO GP
           IF GPK IS NUMERIC
               DISPLAY "GRP-PK-OK T" ELSE DISPLAY "GRP-PK-OK F" END-IF
           MOVE X"2710" TO GB
           IF GBN IS NUMERIC
               DISPLAY "GRP-BN-BAD T" ELSE DISPLAY "GRP-BN-BAD F" END-IF
           MOVE X"0063" TO GB
           IF GBN IS NUMERIC
               DISPLAY "GRP-BN-OK T" ELSE DISPLAY "GRP-BN-OK F" END-IF
           OPEN OUTPUT F1
           WRITE FR FROM BAD-PK
           WRITE FR FROM OK-PK
           CLOSE F1
           OPEN INPUT F1
           READ F1
           IF FP IS NUMERIC
               DISPLAY "READ-PK-BAD T" ELSE DISPLAY "READ-PK-BAD F" END-IF
           READ F1
           IF FP IS NUMERIC
               DISPLAY "READ-PK-OK T" ELSE DISPLAY "READ-PK-OK F" END-IF
           CLOSE F1
           CALL "PB1466SUB" USING BAD-PK
           MOVE 12 TO GBN
           ADD 5 TO GBN
           IF GBN IS NUMERIC
               DISPLAY "ARITH " GBN " T" ELSE DISPLAY "ARITH " GBN " F"
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1466SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP PIC 9(3) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION USING LP.
           IF LP IS NUMERIC
               DISPLAY "REF-PK-BAD T" ELSE DISPLAY "REF-PK-BAD F" END-IF
           GOBACK.
       END PROGRAM PB1466SUB.
       END PROGRAM PB1466SIC.
*>--- test
*> id: pb4763_class_condition_function_identifier_subject
*> rules: [GR-8.8.4.4.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB4763 (review R2-1): a function-identifier written SOLE is an identifier (ISO 8.5.2.12 items 3-7 make a
      *> numeric function a category-numeric data item), so it is identifier-1 of a class condition (8.8.4.4.2). A function
      *> that folds at bind time (FUNCTION LENGTH, FUNCTION E) is the same identifier, not a literal; the numeric class
      *> condition over a numeric value is true.
      *>   cite.py --check 8.8.4.4.2 "identifier-1" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POS4763A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(A) IS NUMERIC
               DISPLAY "LENGTH T"
           ELSE
               DISPLAY "LENGTH F"
           END-IF
           IF FUNCTION BYTE-LENGTH(A) IS NUMERIC
               DISPLAY "BYTE-LENGTH T"
           ELSE
               DISPLAY "BYTE-LENGTH F"
           END-IF
           IF FUNCTION LENGTH("ABC") IS NUMERIC
               DISPLAY "LITERAL-ARG T"
           ELSE
               DISPLAY "LITERAL-ARG F"
           END-IF
           EVALUATE FUNCTION LENGTH(A)
               WHEN NUMERIC DISPLAY "EVALUATE T"
               WHEN OTHER DISPLAY "EVALUATE F"
           END-EVALUATE
           GOBACK.
END PROGRAM POS4763A.
*>--- test
*> id: pb109_class_condition_alphabet
*> rules: [GR-8.8.4.4.4-3, DOC-A.1-187]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 8.8.4.4.4 GR3 a (kb/Work PB109 - it was a loud staged value): "If alphabet-name-1 is specified, the
      *> condition is true if the content of the data item referenced by identifier-1 consists entirely of characters
      *> in the coded character set identified by alphabet-name-1 in the SPECIAL-NAMES paragraph." Which SET each
      *> phrase identifies is 12.3.7.4 GR7 + Table 6 (the CodedCharacterSet determinations, CONFORMANCE.md):
      *> STANDARD-1 = the 128 ISO/IEC 646 IRV characters (the identity on U+0000-U+007F); a literal-phrase alphabet's
      *> set contains EVERY native character (GR7 k4 - the unspecified characters are IN the set at remapped
      *> positions), so membership of it is true for any content; GR1 makes a zero-length operand false; GR2 NOT.
      *>
      *> What each line proves:
      *>   STD-ASCII=yes  - "Hi!" is all ISO 646.
      *>   STD-ACCENT=no  - an accented letter (U+00E9) is outside STANDARD-1's 128.
      *>   NOT-STD=yes    - the NOT form reverses (GR2).
      *>   REV-ANY=yes    - a literal alphabet's coded character set is total (GR7 k4), whatever its sequence.
      *>   STD-SPACE=yes  - space IS an ISO 646 character (membership, not the ALPHABETIC letter rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB109CC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1
           ALPHABET REV IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(3) VALUE "Hi!".
       01  E               PIC X VALUE "é".
       01  SP3             PIC X(3) VALUE "a b".
       PROCEDURE DIVISION.
           IF A IS STD DISPLAY "STD-ASCII=yes" ELSE DISPLAY "STD-ASCII=no" END-IF
           IF E IS STD DISPLAY "STD-ACCENT=yes" ELSE DISPLAY "STD-ACCENT=no" END-IF
           IF E IS NOT STD DISPLAY "NOT-STD=yes" ELSE DISPLAY "NOT-STD=no" END-IF
           IF E IS REV DISPLAY "REV-ANY=yes" ELSE DISPLAY "REV-ANY=no" END-IF
           IF SP3 IS STD DISPLAY "STD-SPACE=yes" ELSE DISPLAY "STD-SPACE=no" END-IF
           GOBACK.
END PROGRAM PB109CC.
*>--- test
*> id: pb760_classification_national_group
*> rules: [GR-8.8.4.4.4-3, GR-12.3.6.4-5, GR-12.3.6.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 12.3.6.4 GR5 establishes TWO character classifications - a)-e) the ALPHANUMERIC one,
      *> f)-j) the NATIONAL one - and GR7 names their consumers: a) "the uppercase and lowercase mappings of
      *> characters for the UPPER-CASE and LOWER-CASE intrinsic functions" and b) the ALPHABETIC class tests. The
      *> OPERAND's class chooses between them, and 13.18.29.4 GR2 b) makes a GROUP-USAGE NATIONAL group "an
      *> elementary data item of usage national and class and category national" (kb/Work PB760).
      *> Here the two classifications genuinely DIFFER - alphanumeric en-US, national tr-TR - so the wrong table
      *> gives a different ANSWER, not the same one: in tr the uppercase of "i" is U+0130 (ORD 305) and the
      *> lowercase of "I" is U+0131 (ORD 306); in en they are "I" (ORD 74) and "i" (ORD 106).
      *>   NG   (national group)          -> national table    UP 305 / LO 306
      *>   NE   (its elementary PIC N twin) -> national table  UP 305 / LO 306   (must AGREE with NG)
      *>   NG (1:1) (ref-mod slice, class national, 8.4.3.3.4 GR6) -> national table  UP 305
      *>   NATIONAL-OF(XE) (a national function result)       -> national table  UP 305
      *>   XE   (PIC X control)            -> alphanumeric table UP 74 / LO 106
      *> Every outcome is witnessed by FUNCTION ORD, never by the console echo.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB760CLASSIFYNG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION
           FOR ALPHANUMERIC IS EN FOR NATIONAL IS TR.
       SPECIAL-NAMES.
           LOCALE EN IS "en-US"
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NG-A PIC N(2) VALUE N"ii".
       01 NGU GROUP-USAGE NATIONAL.
          05 NGU-A PIC N(2) VALUE N"II".
       01 NE  PIC N(2) VALUE N"ii".
       01 NEU PIC N(2) VALUE N"II".
       01 XE  PIC X(2) VALUE "ii".
       01 XEU PIC X(2) VALUE "II".
       01 NR  PIC N(2).
       01 XR  PIC X(2).
       01 K   PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE(NG) TO NR
           MOVE FUNCTION ORD(NR(1:1)) TO K
           DISPLAY "UP-NG=" K
           MOVE FUNCTION UPPER-CASE(NE) TO NR
           MOVE FUNCTION ORD(NR(1:1)) TO K
           DISPLAY "UP-NE=" K
           MOVE FUNCTION UPPER-CASE(NG(1:1)) TO NR
           MOVE FUNCTION ORD(NR(1:1)) TO K
           DISPLAY "UP-NG-SLICE=" K
           MOVE FUNCTION UPPER-CASE(FUNCTION NATIONAL-OF(XE)) TO NR
           MOVE FUNCTION ORD(NR(1:1)) TO K
           DISPLAY "UP-NATIONAL-OF=" K
           MOVE FUNCTION UPPER-CASE(XE) TO XR
           MOVE FUNCTION ORD(XR(1:1)) TO K
           DISPLAY "UP-XE=" K
           MOVE FUNCTION LOWER-CASE(NGU) TO NR
           MOVE FUNCTION ORD(NR(1:1)) TO K
           DISPLAY "LO-NG=" K
           MOVE FUNCTION LOWER-CASE(NEU) TO NR
           MOVE FUNCTION ORD(NR(1:1)) TO K
           DISPLAY "LO-NE=" K
           MOVE FUNCTION LOWER-CASE(XEU) TO XR
           MOVE FUNCTION ORD(XR(1:1)) TO K
           DISPLAY "LO-XE=" K
           GOBACK.
END PROGRAM PB760CLASSIFYNG.
*>--- test
*> id: pb64t5_classification_unavailable
*> rules: [GR-8.8.4.4.4-3, GR-14.6.6-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.2.1 — "If the locale is not found during an operation requiring a locale, the EC-LOCALE-MISSING exception
      *> condition is set to exist and the operation is unsuccessful" — for a CHARACTER CLASSIFICATION (12.3.6.4 GR5 a)
      *> naming a DECLARED locale no environment provides: DETERMINATION L1 makes availability a RUN-TIME property (the
      *> compiler never resolves an external identification), so the program compiles and the condition is raised AT USE
      *> by the operations that require the classification locale — the class tests (GR7 b) and the case functions
      *> without a LOCALE phrase (GR7 a) — through the ONE 8.2.1 gate (LocaleFacts.Require). Table 13 (14.6.13.1.6) makes
      *> EC-LOCALE-MISSING FATAL; with checking ON the USE declarative observes it and RESUME AT NEXT STATEMENT continues;
      *> with checking OFF the coded character set's behavior stands (14.6.13.1.3 #8 — the implementor's determination,
      *> CONFORMANCE.md 4 item 5). Increment T5 of docs/rearchitecture/DESIGN-locale-facility.md (kb/Work PB64).
      *>
      *> What each line proves:
      *>   OFF-ALPHA / OFF-UP — checking off: "ab cd" IS ALPHABETIC (the coded character set's 8.8.4.4.4 GR3 b2 set, space
      *>                        included) and UPPER-CASE("i") → "I" (ORD 74) — the implementor's correspondence (15.97.4 r4)
      *>                        stands, and nothing is raised.
      *>   HANDLED / ON-ALPHA — after >>TURN EC-LOCALE-MISSING CHECKING ON the class test raises; the IF statement is
      *>                        interrupted (14.6.13.1.3 #5 — the declarative runs, RESUME AT NEXT STATEMENT), so VERDICT
      *>                        keeps its initial "?" — displayed to prove the statement did not silently complete.
      *>   HANDLED / ON-UP    — the case function raises too; the MOVE is interrupted and S keeps "????".
      *> Every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5MISS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS XX.
       SPECIAL-NAMES.
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SPACED          PIC X(5) VALUE "ab cd".
       01  S               PIC X(4) VALUE "????".
       01  N               PIC 9(5).
       01  VERDICT         PIC X VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           IF SPACED IS ALPHABETIC DISPLAY "OFF-ALPHA=yes" ELSE DISPLAY "OFF-ALPHA=no" END-IF
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "OFF-UP=" N
           MOVE "????" TO S
       >>TURN EC-LOCALE-MISSING CHECKING ON
           IF SPACED IS ALPHABETIC MOVE "y" TO VERDICT ELSE MOVE "n" TO VERDICT END-IF
           DISPLAY "ON-ALPHA=" VERDICT
           MOVE FUNCTION UPPER-CASE("i") TO S
           DISPLAY "ON-UP=" S
           GOBACK.
END PROGRAM PB64T5MISS.
*>--- test
*> id: pb64t5_character_classification
*> rules: [GR-8.8.4.4.4-3, SR-12.3.6.3-3, GR-12.3.6.4-5, GR-12.3.6.4-7, GR-14.6.6-2, RV-15.57.4-3, RV-15.57.4-5, RV-15.57.4-6, RV-15.97.4-1, RV-15.97.4-3, RV-15.97.4-5, RV-15.97.4-6, FMT-12.3.6.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 12.3.6 OBJECT-COMPUTER CHARACTER CLASSIFICATION (Annex A.4.9 item 7) with its two consumers (12.3.6.4 GR7):
      *> the UPPER-CASE / LOWER-CASE case mapping (15.97.4 r3 / 15.57.4 r3 — without a LOCALE phrase, the classification
      *> locale's LC_CTYPE) and the ALPHABETIC / ALPHABETIC-UPPER / ALPHABETIC-LOWER class tests (8.8.4.4.4 GR3 b1/c1/d1)
      *> — increment T5 of docs/rearchitecture/DESIGN-locale-facility.md (kb/Work PB64). The classification here is a
      *> NAMED locale, Turkish (12.3.6.4 GR5 a): in tr the uppercase of "i" is the DOTTED capital I (U+0130) and the
      *> lowercase of "I" is the DOTLESS small i (U+0131) — the one case mapping a locale visibly changes.
      *> Every outcome is witnessed by FUNCTION ORD (the code point + 1), never by the console echo (the harness
      *> normalizes nothing inside a literal, but a reader cannot tell U+0130 from U+0049 by eye).
      *>
      *> What each line proves:
      *>   UP-I  — UPPER-CASE("i") under the Turkish classification → U+0130 (ORD 305); LO-I — LOWER-CASE("I") → U+0131
      *>           (ORD 306). DETERMINATION L9: the mapping is simple (1:1), so the lengths are unchanged (LEN-UP/LEN-LO).
      *>   UP-A  — a letter whose mapping the locale does not tailor maps as always ("a" → "A", ORD 66).
      *>   ALPHA-TR — 8.8.4.4.4 GR3 b1: under a classification locale, ALPHABETIC is "characters identified as alphabetic
      *>           in LC_CTYPE" — the dotless "ı" (not in the Latin set A–Z/a–z) IS alphabetic there; and, as the rule
      *>           reads, SPACE is not (b2, the no-locale case, names space; b1 does not): "ab cd" is NOT alphabetic
      *>           under the classification (ALPHA-SP) — a documented reading (CONFORMANCE.md).
      *>   UPPER-TR / LOWER-TR — ALPHABETIC-UPPER / -LOWER over the tailored letters (d1 / c1).
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5CC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(4).
       01  N               PIC 9(5).
       01  DOTLESS         PIC X VALUE "ı".
       01  SPACED          PIC X(5) VALUE "ab cd".
       01  UPCASE          PIC X(2) VALUE "İI".
       01  LOCASE          PIC X(2) VALUE "ıi".
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "UP-I=" N
           MOVE FUNCTION LENGTH(FUNCTION UPPER-CASE("i")) TO N
           DISPLAY "LEN-UP=" N
           MOVE FUNCTION LOWER-CASE("I") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "LO-I=" N
           MOVE FUNCTION LENGTH(FUNCTION LOWER-CASE("I")) TO N
           DISPLAY "LEN-LO=" N
           MOVE FUNCTION UPPER-CASE("a") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "UP-A=" N
           IF DOTLESS IS ALPHABETIC DISPLAY "ALPHA-TR=yes" ELSE DISPLAY "ALPHA-TR=no" END-IF
           IF SPACED IS ALPHABETIC DISPLAY "ALPHA-SP=yes" ELSE DISPLAY "ALPHA-SP=no" END-IF
           IF UPCASE IS ALPHABETIC-UPPER DISPLAY "UPPER-TR=yes" ELSE DISPLAY "UPPER-TR=no" END-IF
           IF LOCASE IS ALPHABETIC-LOWER DISPLAY "LOWER-TR=yes" ELSE DISPLAY "LOWER-TR=no" END-IF
           IF LOCASE IS ALPHABETIC-UPPER DISPLAY "UPPER-LO=yes" ELSE DISPLAY "UPPER-LO=no" END-IF
           GOBACK.
END PROGRAM PB64T5CC.
*>--- test
*> id: message-tag-refused-class-condition
*> rules: [SR-8.8.4.4.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 8.8.4.4.3 SR1: "Identifier-1 shall not reference a data item of class index, message-tag, object, or
      *> pointer, nor a strongly-typed group, nor a variable-length group." (cite.py --check 8.8.4.4.3 OK, SR 1.)
      *> The class condition IS NUMERIC is written over a message tag, which SR1 refuses: it can fail only if the
      *> operand is not classified as class message-tag.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDCLASSCONDITIO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF T IS NUMERIC DISPLAY "X" END-IF
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDCLASSCONDITIO.
*>--- test
*> id: pb571-class-condition-index-operand
*> rules: [SR-8.8.4.4.3-1, GR-13.18.60.4-10]
*> portable: unverified
*>---
      *> ISO 8.8.4.4.3 SR1: "Identifier-1 shall not reference a data item of class index, message-tag,
      *> object, or pointer, nor a strongly-typed group, nor a variable-length group." The rule is
      *> version-invariant - the class condition and USAGE INDEX both exist at COBOL-85 - so every edition
      *> rejects.
      *>
      *> It was a WRONG ANSWER, not a missing refusal (kb/Work PB571). An index data item's storage profile
      *> carries category NUMERIC because the occurrence number IS a number, and the operand screen returned
      *> early unless the operand's category was boolean, so SR1 was never asked of anything: this program
      *> compiled clean and PRINTED "IX IS NUMERIC" - the precise contradiction of 13.18.60.4 GR10, "The
      *> class and category of an index data item are index".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB571NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 3
           IF IX IS NUMERIC
               DISPLAY "IX IS NUMERIC"
           END-IF
           STOP RUN.
*>--- test
*> id: pb64t5-class-condition-locale-alphabet
*> rules: [SR-8.8.4.4.3-2]
*> portable: unverified
*>---
      *> ISO 8.8.4.4.3 SR2: "Alphabet-name-1 shall not reference an alphabet associated with a locale." An ALPHABET ...
      *> IS LOCALE defines a collating sequence, not a coded character set (12.3.7.4 GR7 Table 6), so a class condition
      *> cannot test membership of it - COBOL1669 locale-alphabet-not-a-charset (kb/Work PB64 T5) - for an alphabet
      *> of EITHER class: the alphanumeric LOC and the FOR NATIONAL NLOC (the one predicate, DataBinder.IsLocaleAlphabet).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5SR2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE
           ALPHABET NLOC FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "abc".
       01 N PIC N(3) VALUE N"abc".
       PROCEDURE DIVISION.
           IF X IS LOC DISPLAY "yes" END-IF.
           IF N IS NLOC DISPLAY "yes" END-IF.
           STOP RUN.
