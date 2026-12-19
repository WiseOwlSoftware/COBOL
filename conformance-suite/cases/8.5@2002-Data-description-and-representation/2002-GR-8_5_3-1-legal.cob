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
      *> test WRONG: §2002:14.8.4.2 SR11: in a CALL without a program
      *> prototype no argument passed by reference may be a
      *> strongly-typed group item; W is one, so a program-prototype
      *> CALL is needed; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
