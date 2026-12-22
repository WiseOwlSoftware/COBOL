*>--- conformance-case
*> id: pb7724-currency-string-all-spaces
*> rules: [SR-12.3.7.3-23]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724CS.
      *> 12.3.7.3 SR23 a) (2002 12.2.6.2 SR20 a), 2014 12.3.6.2 SR23 a)): with the PICTURE
      *> SYMBOL phrase, literal-7 "shall contain at least one nonspace character".
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "  " WITH PICTURE SYMBOL "U".
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
