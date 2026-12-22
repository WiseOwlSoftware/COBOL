      *>--- conformance-case
      *> id: pb7765_currency_extended_letter_case
      *> rules: [DOC-A.1-44, SR-12.3.7.3-20, SR-12.3.7.3-22, SR-12.3.7.3-27, SR-13.18.40.3-3,
      *>    2002-GR-12.2.6.3-13, 2002-SR-12.2.6.2-23, 2002-SR-13.16.38.2-3,
      *>    2014-SR-12.3.6.2-20, 2014-SR-12.3.6.2-27, 2014-SR-13.18.40.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the extended letters are in the set of
      *> characters a literal may hold is the implementor's (kb/Work PB7765).
      *> A currency symbol that is an extended letter is a character of the
      *> COBOL character repertoire (§2002:8.1.2, §2014:8.1.2, §2023:8.1.3.1:
      *> "The COBOL character repertoire consists of the basic letters, basic
      *> digits, basic special characters, and extended letters"), so its case
      *> equivalence is the edition's own case mapping:
      *>  2023 "In all other cases, compile-time equivalence to that currency
      *>    symbol is determined as specified in 8.1.3" (§2023:12.3.7.3 SR20),
      *>    and there "An uppercase extended letter is treated as though it were
      *>    folded to its corresponding lowercase extended letter, if any, in
      *>    accordance with the case mapping described in Annex C"
      *>    (§2023:8.1.3.2 GR4b);
      *>  2014 the same (§2014:12.3.6.2 SR20, §2014:8.1.2.1 GR4c, Annex C);
      *>  2002 "If the currency symbol is a lowercase letter, it is treated as
      *>    its uppercase equivalent" (§2002:12.2.6.3 GR13), with the mapping
      *>    of Annex D; a letter is "A basic letter or an extended letter".
      *> Derivation (1.5 under 9.99 is 1.50, the clause's currency string
      *> before it):
      *>  EA  symbol é, written É: (00C9,00E9) is in each edition's list.
      *>  SG  symbol Σ, written σ: (03A3,03C3) is in each edition's list.
      *>  LS  symbol ſ (U+017F): no list maps it, so it is no lowercase S,
      *>      and the excluded letter S of SR22 and SR27 (SR23 of 2002) does
      *>      not exclude it. A host whose upper case of ſ is S refuses it.
      *>  MI, MU  symbols µ (U+00B5) and μ (U+03BC): no list maps µ, so they
      *>      are two symbols and may have two currency strings (SR21; SR22
      *>      of 2002). A host that gives them one upper case refuses them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é"
           CURRENCY SIGN IS "SIG" WITH PICTURE SYMBOL "Σ"
           CURRENCY SIGN IS "LGS" WITH PICTURE SYMBOL "ſ"
           CURRENCY SIGN IS "MIC" WITH PICTURE SYMBOL "µ"
           CURRENCY SIGN IS "MUU" WITH PICTURE SYMBOL "μ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EA PIC É9.99.
       01 WS-SG PIC σ9.99.
       01 WS-LS PIC ſ9.99.
       01 WS-MI PIC µ9.99.
       01 WS-MU PIC μ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-EA.
           DISPLAY "EA=[" WS-EA "]".
           MOVE 1.5 TO WS-SG.
           DISPLAY "SG=[" WS-SG "]".
           MOVE 1.5 TO WS-LS.
           DISPLAY "LS=[" WS-LS "]".
           MOVE 1.5 TO WS-MI.
           DISPLAY "MI=[" WS-MI "]".
           MOVE 1.5 TO WS-MU.
           DISPLAY "MU=[" WS-MU "]".
           STOP RUN.
