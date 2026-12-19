      *>--- conformance-case
      *> id: 2002-GR-8_5_3-1-legal
      *> rules: [2002-GR-8.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 GR1 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Currency symbols match if and only if the
      *> corresponding currency strings are the same. Both MONEY-T
      *> declarations use "EUR", so the types are equivalent and the
      *> CALL is valid; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> Corrected by hand: a program prototype's data division may
      *> contain only a linkage section (§2002:10.5.2 SR5e), so the
      *> prototype declares its type there (TYPEDEF is restricted only
      *> to level 1, §2002:13.14.2 SR14), equivalent to the
      *> declarations of the other source units (§2002:8.5.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSUB IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01 MONEY-T TYPEDEF STRONG.
          05 M-AMT PIC U999.
       01 P TYPE MONEY-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM CURSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURMATCH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       REPOSITORY.
           PROGRAM CURSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MONEY-T TYPEDEF STRONG.
          05 M-AMT PIC U999.
       01 W TYPE MONEY-T.
       PROCEDURE DIVISION.
           CALL CURSUB USING W
           DISPLAY "[" M-AMT OF W "]"
           STOP RUN.
       END PROGRAM CURMATCH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MONEY-T TYPEDEF STRONG.
          05 M-AMT PIC U999.
       LINKAGE SECTION.
       01 P TYPE MONEY-T.
       PROCEDURE DIVISION USING P.
           MOVE 42 TO M-AMT OF P
           GOBACK.
       END PROGRAM CURSUB.
