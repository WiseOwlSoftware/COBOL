      *>--- conformance-case
      *> id: pb7765_currency_annex_c_pairs_2014
      *> rules: [SR-12.3.7.3-20, SR-13.18.40.3-3, 2014-SR-12.3.6.2-20,
      *>    2014-SR-13.18.40.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the extended letters are in the set of
      *> characters a literal may hold is the implementor's (kb/Work PB7765).
      *>
      *> Two mappings Annex C of 2014 and 2023 has and Annex D of 2002 has
      *> not: (212B,00E5), the ANGSTROM SIGN and å, and (2126,03C9), the OHM
      *> SIGN and ω. The symbols are extended letters, so the PICTURE may write
      *> either letter of the pair (§2014:12.3.6.2 SR20 over §2014:8.1.2.1
      *> GR4c; §2023:12.3.7.3 SR20 over §2023:8.1.3.2 GR4b). (00C5,00E5) and
      *> (03A9,03C9) are in the same list, so Å and Ω are the same symbols too.
      *> 1.5 under 9.99 is 1.50 with the clause's string before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "ANG" WITH PICTURE SYMBOL "Å"
           CURRENCY SIGN IS "OHM" WITH PICTURE SYMBOL "Ω".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A1 PIC å9.99.
       01 WS-A2 PIC Å9.99.
       01 WS-A3 PIC Å9.99.
       01 WS-O1 PIC ω9.99.
       01 WS-O2 PIC Ω9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-A1.
           DISPLAY "A1=[" WS-A1 "]".
           MOVE 1.5 TO WS-A2.
           DISPLAY "A2=[" WS-A2 "]".
           MOVE 1.5 TO WS-A3.
           DISPLAY "A3=[" WS-A3 "]".
           MOVE 1.5 TO WS-O1.
           DISPLAY "O1=[" WS-O1 "]".
           MOVE 1.5 TO WS-O2.
           DISPLAY "O2=[" WS-O2 "]".
           STOP RUN.
