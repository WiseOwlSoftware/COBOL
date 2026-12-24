      *>--- conformance-case
      *> id: edited_sign_conforms_to_the_locale
      *> rules: [2002-GR-13.16.38.4-13]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR13: with the symbol + "the manner of
      *> representing positive and negative numbers is determined
      *> from the locale". TEST-NUMVAL-C with the LOCALE keyword
      *> reads the signs of the same category, LC_MONETARY, of the
      *> same locale, the current one (GR9; §2002:15.55.2 6), and
      *> returns 0 for an argument that conforms (§2002:15.76.3 1).
      *> A positive and a negative value are edited, so each edited
      *> form conforms, whatever the signs of the locale are and
      *> wherever they stand; the locale may have an empty sign.
      *> No zero is suppressed, so no space stands between a sign
      *> and the digits, and the items are national, which every
      *> character of the locale fields has a form in
      *> (§2002:15.55.2 6b.2). Fails if a sign is written another
      *> way than the locale's; a missing sign is not caught, since
      *> the argument "may contain" one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC +9(3) LOCALE SIZE IS 40
               USAGE NATIONAL.
       01  X PIC N(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123 TO E
           MOVE E TO X
           IF FUNCTION TEST-NUMVAL-C (X LOCALE) = 0
               DISPLAY "POSITIVE CONFORMS"
           ELSE
               DISPLAY "WRONG: POSITIVE"
           END-IF
           MOVE -123 TO E
           MOVE E TO X
           IF FUNCTION TEST-NUMVAL-C (X LOCALE) = 0
               DISPLAY "NEGATIVE CONFORMS"
           ELSE
               DISPLAY "WRONG: NEGATIVE"
           END-IF
           STOP RUN.
