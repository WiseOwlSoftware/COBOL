      *>--- conformance-case
      *> id: pb6663-strong-type-currency-nonascii-lowercase-differs
      *> rules: [GR-8.5.3.1-1]
      *> accept: []
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6663. §2023:8.5.3.1 exception 1: "Currency symbols
      *> match if and only if the corresponding currency strings are
      *> the same." The symbol is the lowercase letter e-acute, which
      *> COBOL 2002 folds to no other character (kb/Work PB6162), so
      *> the symbol stays as written in the folded character-string.
      *> The prototype's symbol stands for "EUR", the caller's for
      *> "USD": the strings differ, the PICTUREs do not match, the two
      *> TC types are not the same type and the CALL is refused. The
      *> identity once uppercased the character-string but searched
      *> it for the lowercase symbol, lost the currency string and
      *> called the pair equal. Twin: pb6663-strong-type-currency-nonascii-lowercase-match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663NS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM PB6663NS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "é".
       REPOSITORY.
           PROGRAM PB6663NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL PB6663NS USING A.
           DISPLAY "A=[" A "]".
           STOP RUN.
       END PROGRAM PB6663N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6663NS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC éé9.
       LINKAGE SECTION.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
           MOVE 42 TO AMT OF L.
           GOBACK.
       END PROGRAM PB6663NS.
