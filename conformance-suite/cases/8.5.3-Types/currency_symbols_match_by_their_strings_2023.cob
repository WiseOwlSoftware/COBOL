      *>--- conformance-case
      *> id: currency_symbols_match_by_their_strings_2023
      *> rules: [GR-8.5.3.1-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.3.1 exception 1: "Currency symbols match if and only
      *> if the corresponding currency strings are the same." The
      *> prototype and the definition of the called program describe
      *> the item of type TC with the symbol U, the caller with the
      *> symbol $; the currency string of both is "$". So the
      *> declarations are equivalent, and the strongly-typed argument
      *> is of the type of the formal parameter (§2023:14.8.2.2 SR2).
      *> The called program moves 42 to the item: $42.
      *> Fails if the symbols are compared in place of the strings: the
      *> CALL is refused. l1c34-strong-type-currency-string-differs
      *> shows the refusal for one symbol and two strings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCURS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT PIC UU9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM C8BCURS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCUR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM C8BCURS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT PIC $$9.
       01  A TYPE TC.
       01  AX PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO AMT OF A
           MOVE AMT OF A TO AX
           DISPLAY "[" AX "]"
           CALL C8BCURS USING A
           MOVE AMT OF A TO AX
           DISPLAY "[" AX "]"
           STOP RUN.
       END PROGRAM C8BCUR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCURS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT PIC UU9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE 42 TO AMT OF L
           GOBACK.
       END PROGRAM C8BCURS.
