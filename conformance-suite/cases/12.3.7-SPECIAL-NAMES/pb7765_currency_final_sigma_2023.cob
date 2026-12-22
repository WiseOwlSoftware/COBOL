      *>--- conformance-case
      *> id: pb7765_currency_final_sigma_2023
      *> rules: [SR-12.3.7.3-20, SR-12.3.7.3-21, SR-12.3.7.3-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the extended letters are in the set of
      *> characters a literal may hold is the implementor's (kb/Work PB7765).
      *>
      *> Final sigma ς (U+03C2) and σ (U+03C3) are two currency symbols at 2023:
      *> Annex C.2 has no mapping of U+03C2 (the change to (03C2,03C3) is item
      *> 14 of §2023:E.2, which deleted it), and §2023:12.3.7.3 SR20 sends an
      *> extended letter to that mapping. So SR21 lets them have two currency
      *> strings, and each inserts its own before 1.50. At 2002 and 2014 the
      *> pair is one symbol (pb7765-currency-final-sigma-rebound). A host whose
      *> upper case of both is Σ refuses this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "FIN" WITH PICTURE SYMBOL "ς"
           CURRENCY SIGN IS "SIG" WITH PICTURE SYMBOL "σ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FS PIC ς9.99.
       01 WS-SS PIC σ9.99.
       01 WS-SU PIC Σ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-FS.
           DISPLAY "FS=[" WS-FS "]".
           MOVE 1.5 TO WS-SS.
           DISPLAY "SS=[" WS-SS "]".
           MOVE 1.5 TO WS-SU.
           DISPLAY "SU=[" WS-SU "]".
           STOP RUN.
