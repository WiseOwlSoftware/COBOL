      *>--- conformance-case
      *> id: special_names_words_left_out_in_the_other_clauses
      *> rules: [FMT-12.3.7.2, 2014-FMT-12.3.6.1]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.3-37, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.2 (§2014:12.3.6.1): FOR and IS are not underlined,
      *> so each is an optional word wherever the format prints it.
      *> A06SNW leaves them out of the ALPHABET clause of either class,
      *> of the feature-name and the device-name entry, of the
      *> DECIMAL-POINT and the ORDER TABLE clause, and of the CLASS,
      *> CURRENCY, LOCALE and SYMBOLIC CHARACTERS clauses;
      *> special_names_optional_words_and_ switch_forms has the
      *> switch-name entry. The effects: a line on the device; B and A
      *> lie in the class; the amount is written with a comma and the
      *> currency sign; the symbolic character is the one of its place
      *> in A1, the native set; a string is equal to itself under the
      *> ordering table; N"A" is in A2. A3 has neither FOR and IS nor
      *> a locale-name after LOCALE. S3 and S4 name the class of the
      *> symbolic character without FOR; S3 is the character of S1.
      *> Fails if a word is required in one of the clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06SNW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 ALPHANUMERIC NATIVE
           ALPHABET A2 NATIONAL NATIVE
           ALPHABET A3 NATIONAL LOCALE
           CLASS C5 ALPHANUMERIC "A" "B"
           CURRENCY "#"
           DECIMAL-POINT COMMA
           LOCALE L5 SUITE-LOCALE
           SUITE-FEATURE FE5
           SUITE-DISPLAY-DEVICE DE5
           SYMBOLIC S1 66
           SYMBOLIC S2 66 IN A1
           SYMBOLIC ALPHANUMERIC S3 66
           SYMBOLIC NATIONAL S4 66 IN A2
           ORDER TABLE O5 SUITE-ORDER-TABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(2) VALUE "BA".
       01  Y PIC X.
       01  AMT PIC #9,9.
       01  NA PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DEVICE" UPON DE5
           IF X IS C5 DISPLAY "CLASS" END-IF
           MOVE 1,5 TO AMT
           DISPLAY AMT
           MOVE S1 TO Y
           IF Y = S2 DISPLAY "SYMBOLIC" END-IF
           IF FUNCTION STANDARD-COMPARE (X X O5) = "="
               DISPLAY "ORDER TABLE"
           END-IF
           IF NA IS A2 DISPLAY "NATIONAL ALPHABET" END-IF
           IF Y = S3 DISPLAY "SYMBOLIC ALPHANUMERIC" END-IF
           MOVE S4 TO NA
           IF NA = S4 DISPLAY "SYMBOLIC NATIONAL" END-IF
           STOP RUN.
