      *>--- conformance-case
      *> id: currency_symbol_in_two_source_units
      *> rules: [SR-12.3.7.3-21, 2014-SR-12.3.6.2-21]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR21, §2014:12.3.6.2 SR21: "No two CURRENCY SIGN
      *> clauses within a single source unit shall specify equivalent
      *> currency symbols unless they specify identical currency
      *> strings."
      *> Two programs of one compilation group give the symbol U
      *> different currency strings. They are two source units, so both
      *> clauses are allowed and each program edits with its own string.
      *> Fails if the symbols are kept through the compilation group:
      *> the second clause is refused, or prints the first string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUR2A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC U9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E
           DISPLAY E
           CALL "CUR2B"
           MOVE 6 TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM CUR2A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUR2B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC U9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO E
           DISPLAY E
           GOBACK.
       END PROGRAM CUR2B.
