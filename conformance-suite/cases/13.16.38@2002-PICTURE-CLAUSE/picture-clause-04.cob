      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-pic-cd-sr30-locale-plus-right
      *> rules: [2002-SR-13.16.38.2-30]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR30 - format 2 '+' right of the point
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P330.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC 9.99+ LOCALE IS FR SIZE IS 8.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr31-locale-undeclared
      *> rules: [2002-SR-13.16.38.2-31]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR31 - locale-name not in SPECIAL-NAMES LOCALE
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
      *> FR is declared; NOLOC is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P331.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC ZZ9 LOCALE IS NOLOC SIZE IS 6.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr4-51-characters
      *> rules: [2002-SR-13.16.38.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR4 - "The maximum number of characters allowed
      *> in character-string-1 is 50." The picture below is 51 'X', so
      *> the entry in a record under an OUTPUT CD must be refused at
      *> 2002 (the 2014 and 2023 limit is 63, so it is legal there).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PSR4.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A
               PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g1985-pic-float-edited-bound-yields-to-construct-gate
      *> rules: [2002-SR-13.16.38.2-6]
      *>---
      *> §2002:13.16.38.3 GR12 - "The exponent shall be '+9', '+99',
      *>   '+999', or '+9(n)' where n = 1, 2, or 3."  A floating-point
      *>   numeric-edited PICTURE (the symbol E) is a COBOL-2002
      *>   introduction: ANSI X3.23-1985 has no such form, so a COBOL-85
      *>   compiler must refuse the form itself (COBOL0900, the
      *>   construct gate).  +9(40)E+99 also exceeds every later
      *>   edition's digit bound, but below COBOL-2002 there is no bound
      *>   to measure: a digit-count error (COBOL1658) that named a total
      *>   under a 2002 rule would hide the gate and tell the user about
      *>   a count instead of that the form is not available.  The case
      *>   fails if the refusal is not the construct gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85PFG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9(40)E+99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2002-pic-float-edited-digits-total-refused
      *> rules: [2002-SR-13.16.38.2-6]
      *>---
      *> §2002:13.16.38.2 SR6 - "the number of digit positions described
      *>   by character-string-1 shall range from 1 through 31."  A
      *>   floating-point edited character-string-1 is both parts
      *>   (§2002:13.16.38.3 GR12b), and the exponent's 9s are digit
      *>   positions (§2002:13.16.38.4 GR8).  +9(29)E+999 describes
      *>   29 + 3 = 32, so a COBOL-2002 compiler must refuse it even
      *>   though its significand alone is within 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PFB4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9(29)E+999.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2002-pic-float-edited-significand-32-refused
      *> rules: [2002-SR-13.16.38.2-6]
      *>---
      *> §2002:13.16.38.2 SR6 - "For data items of category numeric and
      *>   numeric-edited, the number of digit positions described by
      *>   character-string-1 shall range from 1 through 31."  The
      *>   significand of +9(32)E+99 describes 32 (COBOL-2014 admits
      *>   36 for a floating-point item, §2014:13.18.40.2 SR12), so a
      *>   COBOL-2002 compiler must refuse the PICTURE; accepting it
      *>   fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PFB3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9(32)E+99.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr7-zero-repeat
      *> rules: [2002-SR-13.16.38.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR7 - a repetition factor of zero
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> the integer in parentheses shall be unsigned and non-zero.
      *> The compiler must refuse the program; accepting it fails
      *> the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU07.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC 9(0).
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-symbols-categories
      *> rules: [2002-SR-13.16.38.2-7, 2002-GR-13.16.38.3-7, 2002-GR-13.16.38.3-10, 2002-GR-13.16.38.3-11, 2002-GR-13.16.38.3-13, 2002-GR-13.16.38.4-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Every item under test sits in a record description entry
      *> written after an OUTPUT CD entry, which implicitly redefines
      *> the CD's record area (§2002:A.1.2.2 SR9), so the PICTURE
      *> rules of §2002:13.16.38 reach it. The CD facility draws the
      *> obsolete warning COBOL0903, which does not fail the case.
      *> Numeric items are never DISPLAYed (DISPLAY's conversion of a
      *> numeric item is the implementor's): they are shown through an
      *> edited item, a comparison, or FUNCTION LENGTH into WLEN.
      *> REP §2002:13.16.38.2 SR7 - A(3) and X(K), 9(K)V99 with the
      *>     constant-name K = 4 give sizes 3, 4, 6. RLONG writes the
      *>     30-character constant-name in a 52-character string: the
      *>     integer's length, not the name's, counts toward the 50
      *>     limit (SR4), so it compiles, size 4 + 19 = 23. Counting
      *>     the name refuses the program; a wrong repeat count fails
      *>     the LEN line.
      *> AE  §2002:13.16.38.3 GR7 - XXBXX and AA/A0A are
      *>     alphanumeric-edited: "ABCD" edits to "AB CD" and
      *>     "AB/C0D" (simple insertion, Table 8).
      *> NE  §2002:13.16.38.3 GR10 - NNBNN/N0N is national-edited:
      *>     N"ABCDEF" edits to N"AB CD/E0F", 9 national positions.
      *> NUM §2002:13.16.38.3 GR11 - S99, S99 LEADING SEPARATE, 99V99,
      *>     9PP, VPP9 are numeric: arithmetic on them works.
      *> SIZ §2002:13.16.38.3 GR13 - sizes: S counted only with
      *>     SEPARATE (2, 3), V and P not counted (4, 1, 1), CR and
      *>     DB two each (5), E counted (9), the first currency
      *>     symbol adds the currency string's 3 characters and each
      *>     later one adds 1 (U999 = 6, UU99 = 6); P's algebraic
      *>     value in a comparison (300, .001), an elementary move
      *>     ("  300") and an arithmetic sender (0.001); B 0 / , . Z *
      *>     E insertion and replacement in the edited values.
      *> FIX §2002:13.16.38.4 GR5 - fixed insertion of + - CR DB and
      *>     the currency string at the symbol's own position, with
      *>     Table 9's results for positive, negative and zero values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT AS 4.
       01  SR7-REPEAT-COUNT-NAME-30-CHARS CONSTANT AS 4.
       01  WLEN  PIC 99.
       01  WSUM  PIC S9V999 VALUE 0.
       01  WE2   PIC -99.
       01  WE4   PIC 99.99.
       01  WE5   PIC 9.999.
       01  WZ5   PIC ZZZZ9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 RA   PIC A(3).
           05 RK   PIC X(K).
           05 RKN  PIC 9(K)V99.
           05 RLONG
               PIC X(SR7-REPEAT-COUNT-NAME-30-CHARS)XXXXXXXXXXXXXXXXXXX
               .
           05 AE1  PIC XXBXX.
           05 AE2  PIC AA/A0A.
           05 NE1  PIC NNBNN/N0N USAGE NATIONAL.
           05 NS1  PIC S99.
           05 NS2  PIC S99 SIGN LEADING SEPARATE.
           05 NV   PIC 99V99.
           05 NP1  PIC 9PP.
           05 NP2  PIC VPP9.
           05 SBO  PIC 1(4).
           05 SB   PIC 99B99.
           05 SZR  PIC 9900.
           05 SSL  PIC 99/99.
           05 SZ   PIC ZZ,ZZ9.99.
           05 SST  PIC **9.
           05 SFE  PIC +9.99E+99.
           05 SC2  PIC UU99.
           05 FP1  PIC +999.
           05 FM1  PIC -999.
           05 FP2  PIC 999+.
           05 FM2  PIC 999-.
           05 FCR  PIC 999CR.
           05 FDB  PIC 999DB.
           05 FC1  PIC U999.
           05 FC2  PIC 999U.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(RA) TO WLEN
           DISPLAY "REP RA=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(RK) TO WLEN
           DISPLAY " RK=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(RKN) TO WLEN
           DISPLAY " RKN=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(RLONG) TO WLEN
           DISPLAY " RLONG=" WLEN
           MOVE "XYZ" TO RA
           MOVE "ABCD" TO RK
           DISPLAY "REP [" RA "][" RK "]"
           MOVE "ABCD" TO AE1 AE2
           DISPLAY "AE [" AE1 "][" AE2 "]"
           MOVE N"ABCDEF" TO NE1
           MOVE FUNCTION LENGTH(NE1) TO WLEN
           IF NE1 = N"AB CD/E0F"
               DISPLAY "NE EDITED OK LEN=" WLEN
           ELSE
               DISPLAY "NE BAD LEN=" WLEN
           END-IF
           MOVE -7 TO NS1
           ADD 3 TO NS1
           MOVE NS1 TO WE2
           DISPLAY "NUM NS1=" WE2 WITH NO ADVANCING
           MOVE -7 TO NS2
           MOVE NS2 TO WE2
           DISPLAY " NS2=" WE2 WITH NO ADVANCING
           MOVE 12.34 TO NV
           ADD 1 TO NV
           MOVE NV TO WE4
           DISPLAY " NV=" WE4
           MOVE 12345 TO NP1
           IF NP1 = 300
               DISPLAY "NP1 ALGEBRAIC 300 OK"
           ELSE
               DISPLAY "NP1 BAD"
           END-IF
           MOVE NP1 TO WZ5
           DISPLAY "NP1 MOVE [" WZ5 "]"
           MOVE .00123 TO NP2
           IF NP2 = .001
               DISPLAY "NP2 ALGEBRAIC .001 OK"
           ELSE
               DISPLAY "NP2 BAD"
           END-IF
           ADD NP2 TO WSUM
           MOVE WSUM TO WE5
           DISPLAY "NP2 ADD " WE5
           MOVE FUNCTION LENGTH(NS1) TO WLEN
           DISPLAY "SIZ NS1=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(NS2) TO WLEN
           DISPLAY " NS2=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(NV) TO WLEN
           DISPLAY " NV=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(NP1) TO WLEN
           DISPLAY " NP1=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(NP2) TO WLEN
           DISPLAY " NP2=" WLEN
           MOVE FUNCTION LENGTH(SBO) TO WLEN
           DISPLAY "SIZ SBO=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(SB) TO WLEN
           DISPLAY " SB=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(SZR) TO WLEN
           DISPLAY " SZR=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(SSL) TO WLEN
           DISPLAY " SSL=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(SZ) TO WLEN
           DISPLAY " SZ=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(SST) TO WLEN
           DISPLAY " SST=" WLEN
           MOVE FUNCTION LENGTH(SFE) TO WLEN
           DISPLAY "SIZ SFE=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(FP1) TO WLEN
           DISPLAY " FP1=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(FCR) TO WLEN
           DISPLAY " FCR=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(FDB) TO WLEN
           DISPLAY " FDB=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(FC1) TO WLEN
           DISPLAY " FC1=" WLEN WITH NO ADVANCING
           MOVE FUNCTION LENGTH(SC2) TO WLEN
           DISPLAY " SC2=" WLEN
           MOVE B"1010" TO SBO
           IF SBO = B"1010"
               DISPLAY "SBO 1010 OK"
           ELSE
               DISPLAY "SBO BAD"
           END-IF
           MOVE 1234 TO SB SZR SSL
           DISPLAY "INS [" SB "][" SZR "][" SSL "]"
           MOVE 1234.5 TO SZ
           MOVE 5 TO SST
           MOVE 0 TO SFE
           DISPLAY "INS [" SZ "][" SST "][" SFE "]"
           MOVE 12 TO FP1 FM1 FP2 FM2 FCR FDB FC1 FC2
           DISPLAY "POS [" FP1 "][" FM1 "][" FP2 "][" FM2 "]["
               FCR "][" FDB "][" FC1 "][" FC2 "]"
           MOVE -12 TO FP1 FM1 FP2 FM2 FCR FDB FC1 FC2
           DISPLAY "NEG [" FP1 "][" FM1 "][" FP2 "][" FM2 "]["
               FCR "][" FDB "][" FC1 "][" FC2 "]"
           MOVE 0 TO FP1 FM1 FP2 FM2 FCR FDB FC1 FC2
           DISPLAY "ZER [" FP1 "][" FM1 "][" FP2 "][" FM2 "]["
               FCR "][" FDB "][" FC1 "][" FC2 "]"
           GOBACK.
       END PROGRAM G2PU01.
      *>--- test
      *> id: g2002u-pic-cd-sr8-point-not-last
      *> rules: [2002-SR-13.16.38.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR8 - a string ending in '.' not last
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> a string ending in '.' must be the last clause, followed
      *> at once by the separator period. The compiler must refuse
      *> the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU08.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC 999., USAGE DISPLAY.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sign-currency-forms
      *> rules: [2002-SR-13.16.38.2-8, 2002-SR-13.16.38.2-9, 2002-SR-13.16.38.2-10, 2002-SR-13.16.38.2-19, 2002-SR-13.16.38.2-20, 2002-SR-13.16.38.2-21, 2002-SR-13.16.38.2-22, 2002-SR-13.16.38.2-23]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The PICTURE syntax rules of §2002:13.16.38.2 reach a record
      *> description entry written after an OUTPUT CD entry
      *> (§2002:A.1.2.2 SR9). Each item writes a form those rules
      *> leave legal; the program must compile (refusing any item
      *> fails the case) and each item must edit as 13.16.38.4 says.
      *> No CURRENCY SIGN clause: the currency symbol is '$'.
      *> E1-E3 §2002:13.16.38.2 SR8 - a string ending in ',' or '.'
      *>       as the last clause, followed by the separator period
      *>       (E2 after a USAGE clause): 12 edits to "012," "012.".
      *> F1-F3 §2002:13.16.38.2 SR9 - '++', '--', '$$': two of one
      *>       floating symbol and no A N X Z 1 9 *; one digit
      *>       position each (§2002:13.16.38.4 GR6, Table 10).
      *> G1-G5 §2002:13.16.38.2 SR10 - S, V, '.', CR, DB, E once each.
      *> H1    §2002:13.16.38.2 SR19 - the floating-point exception:
      *>       '-' in the significand with the exponent's '+'; zero
      *>       edits to " 0.0E+00" (§2002:13.16.38.4 GR8, Table 9).
      *> J1/J2 §2002:13.16.38.2 SR21 - '+' leftmost, '-' rightmost.
      *> G3/G4 §2002:13.16.38.2 SR22 - 'CR' and 'DB' rightmost.
      *> C1-C8 §2002:13.16.38.2 SR23 - the NOTE's six strings $999+
      *>       +999$ +$999 999$+ +$$99 $$99+, and 999$CR, -$999.
      *>       C1-C4, C7, C8 also pin SR20: one fixed currency symbol
      *>       with one editing sign control symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WE1   PIC -9.9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 E1 PIC 999,.
           05 E2 USAGE DISPLAY PIC 999,.
           05 E3 PIC 999..
           05 F1 PIC ++.
           05 F2 PIC --.
           05 F3 PIC $$.
           05 G1 PIC S9V9.
           05 G2 PIC 99.99.
           05 G3 PIC 99CR.
           05 G4 PIC 99DB.
           05 G5 PIC 9.9E+99.
           05 H1 PIC -9.9E+99.
           05 J1 PIC +99.
           05 J2 PIC 99-.
           05 C1 PIC $999+.
           05 C2 PIC +999$.
           05 C3 PIC +$999.
           05 C4 PIC 999$+.
           05 C5 PIC +$$99.
           05 C6 PIC $$99+.
           05 C7 PIC 999$CR.
           05 C8 PIC -$999.
       PROCEDURE DIVISION.
           MOVE 12 TO E1 E2 E3
           DISPLAY "SR8 [" E1 "][" E2 "][" E3 "]"
           MOVE 5 TO F1 F2 F3
           DISPLAY "SR9 POS [" F1 "][" F2 "][" F3 "]"
           MOVE -5 TO F1 F2
           DISPLAY "SR9 NEG [" F1 "][" F2 "]"
           MOVE -1.5 TO G1
           MOVE G1 TO WE1
           MOVE 1.5 TO G2
           MOVE -5 TO G3 G4
           MOVE 0 TO G5
           DISPLAY "SR10 [" WE1 "][" G2 "][" G3 "][" G4 "][" G5 "]"
           MOVE 0 TO H1
           DISPLAY "SR19 [" H1 "]"
           MOVE -5 TO J1 J2
           DISPLAY "SR21 NEG [" J1 "][" J2 "]"
           MOVE 5 TO J1 J2
           DISPLAY "SR21 POS [" J1 "][" J2 "]"
           MOVE 12 TO C1 C2 C3 C4 C5 C6 C7 C8
           DISPLAY "SR23 POS [" C1 "][" C2 "][" C3 "][" C4 "]["
               C5 "][" C6 "][" C7 "][" C8 "]"
           MOVE -12 TO C1 C2 C3 C4 C5 C6 C7 C8
           DISPLAY "SR23 NEG [" C1 "][" C2 "][" C3 "][" C4 "]["
               C5 "][" C6 "][" C7 "][" C8 "]"
           GOBACK.
       END PROGRAM G2PU02.
      *>--- test
      *> id: g2002u-pic-cd-sr9-no-required-symbol
      *> rules: [2002-SR-13.16.38.2-9]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR9 - none of A N X Z 1 9 *, no pair
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> B/0 holds none of A N X Z 1 9 * and no two of '+', '-' or
      *> the currency symbol. The compiler must refuse the program;
      *> accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU09.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC B/0.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
