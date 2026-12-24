      *>--- conformance-case
      *> id: one_currency_symbol_and_one_string_control
      *> rules: [GR-8.5.3.1-1, 2014-GR-8.5.3-1, 2002-GR-8.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 exception 1 (§2002:8.5.3 and §2014:8.5.3
      *> likewise): "Currency symbols match if and only if the
      *> corresponding currency strings are the same."
      *> The control of the refusal of one symbol with two strings: the
      *> caller, the prototype and the definition all give the symbol $
      *> the string "#", so the declarations of TC are equivalent and
      *> the CALL is legal. The caller moves 7 and the called program
      *> 42 to the item.
      *> Fails if the CALL is refused, or if another string than "#" is
      *> inserted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1CURS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT PIC $$9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM A1CURS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1CUR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           PROGRAM A1CURS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT PIC $$9.
       01  A TYPE TC.
       01  AX PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO AMT OF A
           CALL A1CURS USING A
           MOVE AMT OF A TO AX
           DISPLAY "[" AX "]"
           STOP RUN.
       END PROGRAM A1CUR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1CURS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LX PIC X(3).
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT PIC $$9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE AMT OF L TO LX
           DISPLAY "[" LX "]"
           MOVE 42 TO AMT OF L
           GOBACK.
       END PROGRAM A1CURS.
