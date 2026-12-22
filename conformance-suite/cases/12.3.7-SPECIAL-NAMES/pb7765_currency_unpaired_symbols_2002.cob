      *>--- conformance-case
      *> id: pb7765_currency_unpaired_symbols_2002
      *> rules: [SR-12.3.7.3-20, 2002-GR-12.2.6.3-13, 2002-SR-12.2.6.2-22, 2002-SR-13.16.38.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the extended letters are in the set of
      *> characters a literal may hold is the implementor's (kb/Work PB7765).
      *>
      *> Pairs of characters that 2002 does not make one currency symbol.
      *> "No two occurrences of literal-8 may be the same value"
      *> (§2002:12.2.6.2 SR22), and only a letter that is lowercase "is
      *> treated as its uppercase equivalent" (§2002:12.2.6.3 GR13), by the
      *> mapping of Annex D.
      *>  OH, OM  the OHM SIGN (U+2126) and ω: extended letters of Annex C;
      *>          Annex D has (03A9,03C9) and no pair of U+2126.
      *>  CS, CC  ⓐ (U+24D0) and Ⓐ (U+24B6): in no list of Annex C, so they are
      *>          no letters of COBOL ("letter: A basic letter or an extended
      *>          letter", §2002:4), and no rule gives them an equivalent.
      *> Each symbol inserts its own string before 1.50. From 2014 both pairs
      *> are refused with two strings (pb7765-currency-ohm-sign-rebound,
      *> l1c06-currency-non-cobol-equivalent-rebound).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "OHM" WITH PICTURE SYMBOL "Ω"
           CURRENCY SIGN IS "OMG" WITH PICTURE SYMBOL "ω"
           CURRENCY SIGN IS "CSM" WITH PICTURE SYMBOL "ⓐ"
           CURRENCY SIGN IS "CCP" WITH PICTURE SYMBOL "Ⓐ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OH PIC Ω9.99.
       01 WS-OM PIC ω9.99.
       01 WS-CS PIC ⓐ9.99.
       01 WS-CC PIC Ⓐ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-OH.
           DISPLAY "OH=[" WS-OH "]".
           MOVE 1.5 TO WS-OM.
           DISPLAY "OM=[" WS-OM "]".
           MOVE 1.5 TO WS-CS.
           DISPLAY "CS=[" WS-CS "]".
           MOVE 1.5 TO WS-CC.
           DISPLAY "CC=[" WS-CC "]".
           STOP RUN.
