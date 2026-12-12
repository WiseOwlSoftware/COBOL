      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002u-pic-cd-sr21-plus-in-middle
      *> rules: [2002-SR-13.16.38.2-21]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR21 - '+' neither leftmost nor rightmost
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> '+' shall be the leftmost or the rightmost symbol. The
      *> compiler must refuse the program; accepting it fails the
      *> case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU21.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC 9+9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr22-cr-not-rightmost
      *> rules: [2002-SR-13.16.38.2-22]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR22 - 'CR' not rightmost
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> 'CR' shall be the rightmost symbol. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU22.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC 99CR9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr23-currency-in-middle
      *> rules: [2002-SR-13.16.38.2-23]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR23 - '$' neither leftmost nor rightmost
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> the currency symbol shall be leftmost (after an optional
      *> '+' or '-') or rightmost (before an optional '+', '-',
      *> 'CR' or 'DB'). The compiler must refuse the program;
      *> accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU23.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC 9$9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr24-one-float-or-suppress
      *> rules: [2002-SR-13.16.38.2-24]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR24 - no more than one of: a string of two
      *> or more '+', of two or more '-', of two or more currency
      *> symbols, of one or more '*', of one or more 'Z'. Each item
      *> below writes exactly ONE such string, so the rule leaves it
      *> legal; the program must compile (a refusal fails the case) and
      *> each item edits as §2002:13.16.38.4 GR6 and GR7 define.
      *> The items are record description entries under an OUTPUT CD
      *> (an ordinary data description entry there, §2002:A.1.1.2), so
      *> the rule reaches them. COBOL0903 (obsolete facility) is a
      *> warning and does not fail the case.
      *> P1 +$$$  - the NOTE's own valid form: one '+' (not a string
      *>            of two or more) and one currency string. 5 -> "+ $5"
      *>            (GR5 fixed insertion: a positive value gives '+';
      *>            floating '$' placed left of the first nonzero digit,
      *>            GR6a; the leftmost '$' of a string is never a digit
      *>            position, so the item edits 2 digits: " $5").
      *> P2 $$$9  - one currency string. 12 -> " $12".
      *> P3 +++9  - one '+' string. -12 -> " -12" (Table 10).
      *> P4 ---9  - one '-' string. 12 -> "  12" (Table 10: space).
      *> P5 ***9  - one '*' string. 12 -> "**12" (GR7a).
      *> P6 $ZZ9  - one 'Z' string with a FIXED '$' (one currency
      *>            symbol, not a string of two or more). 12 -> "$ 12".
      *> The refusals g2002-pic-cd-sr24a/b/c-* write two strings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PIC24.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC +$$$.
           05 P2 PIC $$$9.
           05 P3 PIC +++9.
           05 P4 PIC ---9.
           05 P5 PIC ***9.
           05 P6 PIC $ZZ9.
       PROCEDURE DIVISION.
           MOVE 5 TO P1
           MOVE 12 TO P2
           MOVE -12 TO P3
           MOVE 12 TO P4
           MOVE 12 TO P5
           MOVE 12 TO P6
           DISPLAY "P1=[" P1 "] P2=[" P2 "] P3=[" P3 "]"
           DISPLAY "P4=[" P4 "] P5=[" P5 "] P6=[" P6 "]"
           GOBACK.
       END PROGRAM G2PIC24.
      *>--- test
      *> id: g2002-pic-cd-sr24a-plus-and-currency
      *> rules: [2002-SR-13.16.38.2-24]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR24 - a '+' string and a currency string
      *> The NOTE: "+++$$$ is invalid". The entry sits in a record
      *> description entry written after an OUTPUT CD entry, an
      *> ordinary data description entry there (§2002:A.1.1.2), so the
      *> rule reaches it. The compiler must refuse the program;
      *> accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P324A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC +++$$$9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr24b-currency-and-z
      *> rules: [2002-SR-13.16.38.2-24]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR24 - a currency string and a 'Z' string
      *> The NOTE: "+++$$$ is invalid". The entry sits in a record
      *> description entry written after an OUTPUT CD entry, an
      *> ordinary data description entry there (§2002:A.1.1.2), so the
      *> rule reaches it. The compiler must refuse the program;
      *> accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P324B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC $$$ZZ9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr24c-minus-and-star
      *> rules: [2002-SR-13.16.38.2-24]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR24 - a '-' string and a '*' string
      *> The NOTE: "+++$$$ is invalid". The entry sits in a record
      *> description entry written after an OUTPUT CD entry, an
      *> ordinary data description entry there (§2002:A.1.1.2), so the
      *> rule reaches it. The compiler must refuse the program;
      *> accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P324C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC --**9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002u-pic-cd-sr25-two-currency
      *> rules: [2002-SR-13.16.38.2-25]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR25 - "For floating insertion, when the
      *> currency symbol is used as the floating insertion symbol, all
      *> occurrences shall be the same currency symbol." "UU$9" is one
      *> floating string of three currency symbols, 'U' (for "EUR"), 'U'
      *> and '$', both declared by CURRENCY SIGN clauses. SR25 is the
      *> only rule it breaks: it is one string of currency symbols
      *> (SR24), its currency symbol is leftmost (SR23), it holds two
      *> identical floating symbols (§2002:13.16.38.3 GR12), and 'U' is a
      *> permitted literal-8 (§2002:12.2.6.2 SR23). The entry, in a
      *> record under an OUTPUT CD, must be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PSR25.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A PIC UU$9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr26-float-right-of-point
      *> rules: [2002-SR-13.16.38.2-26]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR26 - floating '$$' wholly right of the point
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P326.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC 9.$$.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr27-x-national
      *> rules: [2002-SR-13.16.38.2-27]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR27 - 'X' under USAGE NATIONAL
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P327.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC X(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr28-locale-no-digit
      *> rules: [2002-SR-13.16.38.2-28]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR28 - format 2 string with no 'Z' or '9'
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P328.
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
           05 P1 PIC +$ LOCALE IS FR SIZE IS 4.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr29-locale-two-points
      *> rules: [2002-SR-13.16.38.2-29]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR29 - format 2 string with '.' twice
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P329.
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
           05 P1 PIC 9.9.9 LOCALE IS FR SIZE IS 8.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
