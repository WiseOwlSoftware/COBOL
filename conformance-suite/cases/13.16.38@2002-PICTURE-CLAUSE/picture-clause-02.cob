      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-pic-cd-sr13-p-and-point
      *> rules: [2002-SR-13.16.38.2-13]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR13 - 'P' and '.' in one string
      *> PP9.9 writes both symbols the rule makes mutually exclusive.
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P213.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC PP9.9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr14-s-not-first
      *> rules: [2002-SR-13.16.38.2-14]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR14 - 'S' not the first symbol
      *> 9S9: 'S' is present and is not the first symbol.
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P214.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC 9S9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr15-v-apart-from-p
      *> rules: [2002-SR-13.16.38.2-15]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR15 - 'V' not adjacent to the 'P' string
      *> 9V9PP: 'V' neither precedes the first 'P' nor follows the last.
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P215.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC 9V9PP.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr16-v-and-point
      *> rules: [2002-SR-13.16.38.2-16]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR16 - 'V' and '.' in one string
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P316.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC 9V9.9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-record-legal-forms
      *> rules: [2002-SR-13.16.38.2-16, 2002-SR-13.16.38.2-17, 2002-SR-13.16.38.2-18, 2002-SR-13.16.38.2-26, 2002-SR-13.16.38.2-27, 2002-SR-13.16.38.2-28, 2002-SR-13.16.38.2-29, 2002-SR-13.16.38.2-30, 2002-SR-13.16.38.2-31]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The PICTURE syntax rules of §2002:13.16.38.2 reach a record
      *> description entry written after an OUTPUT CD entry, an
      *> ordinary data description entry there (§2002:A.1.1.2). Each
      *> item below writes a form the rules leave legal; the program
      *> must compile and each item must edit as 13.16.38.4 defines.
      *> F1/F2 §2002:13.16.38.2 SR16 - 'V' alone, '.' alone. F1 is
      *>       shown through WSHOW: DISPLAY's own conversion of a
      *>       numeric item is the implementor's (§2002:14.8.10.3 GR1).
      *> F3/F4 §2002:13.16.38.2 SR17 - 'Z' alone, '*' alone (GR7).
      *> F5    §2002:13.16.38.2 SR18 - ZZ9 BLANK WHEN ZERO, no S or *;
      *>       a zero store gives all spaces (§2002:13.16.8.3 GR1).
      *> F6    §2002:13.16.38.2 SR26 - $$9.99, the float left of the
      *>       point; 1.5 edits to " $1.50" (§2002:13.16.38.4 GR6).
      *> F7    §2002:13.16.38.2 SR27 - N(3) USAGE NATIONAL, 3 national
      *>       character positions (§2002:15.39.3 RV2).
      *> L1    §2002:13.16.38.2 SR28 and SR31 - ZZ9, a 'Z' and a '9',
      *>       LOCALE IS FR declared in SPECIAL-NAMES.
      *> L2    §2002:13.16.38.2 SR29 and SR30 - +$Z9.99, '+', '$' and
      *>       '.' once each, '+' and '$' left of the point.
      *> L3    §2002:13.16.38.4 GR10 - BLANK WHEN ZERO over locale
      *>       editing: a zero store gives 8 spaces.
      *> Locale-edited text depends on the runtime locale (GR9, GR12),
      *> so L1/L2 are pinned by their size (§2002:13.16.38.3 GR16) and
      *> by de-editing them back to a number (§2002:14.8.24.3 GR3,
      *> same locale both ways, §2002:13.16.38.4 GR11).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P3OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WBACK  PIC S99V99.
       01  WSHOW  PIC -99.99.
       01  WLEN   PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 F1 PIC 9V99.
           05 F2 PIC 9.99.
           05 F3 PIC ZZ9.
           05 F4 PIC **9.
           05 F5 PIC ZZ9 BLANK WHEN ZERO.
           05 F6 PIC $$9.99.
           05 F7 PIC N(3) USAGE NATIONAL.
           05 L1 PIC ZZ9 LOCALE IS FR SIZE IS 6.
           05 L2 PIC +$Z9.99 LOCALE IS FR SIZE IS 12.
           05 L3 PIC Z9.99 LOCALE IS FR SIZE IS 8 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE 1.5 TO F1
           MOVE F1 TO WSHOW
           DISPLAY "F1=" WSHOW
           MOVE 1.5 TO F2
           DISPLAY "F2=" F2
           MOVE 5 TO F3
           DISPLAY "F3=[" F3 "]"
           MOVE 5 TO F4
           DISPLAY "F4=[" F4 "]"
           MOVE 0 TO F5
           DISPLAY "F5=[" F5 "]"
           MOVE 1.5 TO F6
           DISPLAY "F6=[" F6 "]"
           MOVE "ABC" TO F7
           MOVE FUNCTION LENGTH(F7) TO WLEN
           DISPLAY "F7LEN=" WLEN
           IF F7 = N"ABC" DISPLAY "F7=ABC" ELSE DISPLAY "F7=BAD"
           END-IF
           MOVE 7 TO L1
           MOVE L1 TO WBACK
           MOVE WBACK TO WSHOW
           DISPLAY "L1BACK=" WSHOW
           MOVE FUNCTION LENGTH(L1) TO WLEN
           DISPLAY "L1LEN=" WLEN
           MOVE -12.5 TO L2
           MOVE L2 TO WBACK
           MOVE WBACK TO WSHOW
           DISPLAY "L2BACK=" WSHOW
           MOVE FUNCTION LENGTH(L2) TO WLEN
           DISPLAY "L2LEN=" WLEN
           MOVE 0 TO L3
           DISPLAY "L3=[" L3 "]"
           GOBACK.
       END PROGRAM G2P3OK.
      *>--- test
      *> id: g2002-pic-cd-sr17-z-and-star
      *> rules: [2002-SR-13.16.38.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR17 - 'Z' and '*' in one string
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P317.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC Z*9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr18-star-bwz
      *> rules: [2002-SR-13.16.38.2-18]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR18 - '*' with BLANK WHEN ZERO
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
      *> **9 is numeric-edited, so 13.16.8.2 SR1 admits BLANK
      *> WHEN ZERO; only SR18 forbids the '*'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P318.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC **9 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr19-plus-and-cr
      *> rules: [2002-SR-13.16.38.2-19]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR19 - '+' with 'CR'
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> '+' and 'CR' are mutually exclusive outside a floating-
      *> point edited result; '+' is leftmost and 'CR' rightmost,
      *> so only SR19 is broken. The compiler must refuse the
      *> program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU19.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC +99CR.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr2-not-a-symbol
      *> rules: [2002-SR-13.16.38.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR2 - character-string-1 "shall consist of an
      *> allowable combination of characters from the COBOL character
      *> repertoire used as symbols". 'K' is no PICTURE symbol (none
      *> of the symbols of §2002:13.16.38.3 GR13), and no CURRENCY SIGN
      *> clause makes it one, so "9K9" in a record under an OUTPUT CD
      *> must be refused
      *> at the PICTURE entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PSR2A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC 9K9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr2-precedence
      *> rules: [2002-SR-13.16.38.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR2 - the allowable combinations are those of
      *> 13.16.38.5, Precedence rules: in Table 11 no 'Z' (leading zero
      *> suppression, left of the point) may follow a '9', so "9Z" in a
      *> record under an OUTPUT CD must be refused at the PICTURE entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PSR2B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC 9Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-case-length-currency
      *> rules: [2002-SR-13.16.38.2-2, 2002-SR-13.16.38.2-3, 2002-SR-13.16.38.2-4, 2002-SR-13.16.38.2-25]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Every item is in a record under an OUTPUT CD (§2002:A.1.2.2 SR9).
      *> Each picture is a combination the precedence rules allow
      *> (§2002:13.16.38.2 SR2), so the program must compile and edit.
      *> Z1  §2002:13.16.38.2 SR3 - "zz9.99" is "ZZ9.99": 5.5 edits by
      *>     zero suppression to "  5.50" (§2002:13.16.38.4 GR7); were
      *>     'z' not the symbol 'Z' the entry would not compile.
      *> X1  SR3 - "x(3)" is "X(3)": 3 positions, "ABCD" stores "ABC".
      *> C1  SR3 and SR25 - "uuU9" with PICTURE SYMBOL "U" for "EUR":
      *>     'u' is 'U' (also §2002:12.2.6.3 GR13), so the floating string
      *>     is three occurrences of one currency symbol, which SR25
      *>     requires. Size 3 + 1 + 1 + 1 = 6 (§2002:13.16.38.3 GR13d);
      *>     12 edits to " EUR12" (§2002:13.16.38.4 GR6: one currency
      *>     string just left of the first nonzero digit, spaces before).
      *> C2  SR25 - "$$$9", one symbol '$': size 4, 12 edits to " $12".
      *> P50 §2002:13.16.38.2 SR4 - a character-string of exactly 50
      *>     characters is allowed: 50 'X', length 50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PICCL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC 9(2).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 Z1 PIC zz9.99.
           05 X1 PIC x(3).
           05 C1 PIC uuU9.
           05 C2 PIC $$$9.
           05 P50
               PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5.5 TO Z1
           MOVE FUNCTION LENGTH(Z1) TO L
           DISPLAY "Z1[" Z1 "] LEN " L
           MOVE "ABCD" TO X1
           MOVE FUNCTION LENGTH(X1) TO L
           DISPLAY "X1[" X1 "] LEN " L
           MOVE 12 TO C1
           MOVE FUNCTION LENGTH(C1) TO L
           DISPLAY "C1[" C1 "] LEN " L
           MOVE 12 TO C2
           MOVE FUNCTION LENGTH(C2) TO L
           DISPLAY "C2[" C2 "] LEN " L
           MOVE FUNCTION LENGTH(P50) TO L
           DISPLAY "P50 LEN " L
           GOBACK.
       END PROGRAM G2PICCL.
      *>--- test
      *> id: g2002u-pic-cd-sr20-two-fixed-currency
      *> rules: [2002-SR-13.16.38.2-20]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR20 - two fixed currency symbols
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> only one currency symbol may be used for fixed insertion;
      *> each '$' alone is leftmost or rightmost, so SR23 is kept.
      *> The compiler must refuse the program; accepting it fails
      *> the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU20.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC $99$.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
