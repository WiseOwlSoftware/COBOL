      *>--- conformance-case
      *> id: repository_currency_symbols_of_one_string
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p1, 2014-GR-8.13-p1,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2,
      *>    2002-SR-14.7.1.1-p2, 2002-GR-8.13-p2]
      *> accept: {from: 2002}
      *> files: [C8BRTY.cbl]
      *> compilations: ["C8BRTY.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1: the external repository has "any currency
      *> symbols and their corresponding currency strings defined in
      *> the source unit".
      *> C8BRTY is compiled first, with the update asked for. Its
      *> parameter is of the strong type PRICE, whose item AMOUNT has
      *> the PICTURE $$9,9 with "$" for the currency string "#". This
      *> program has "%" as the symbol of the same string, and
      *> AMOUNT is %%9,9. "Currency symbols match if and only if the
      *> corresponding currency strings are the same" (§2023:8.5.3.1,
      *> §2014:8.5.3, §2002:8.5.3), so the argument and the formal
      *> parameter are "of the same type" (§2023:14.8.2.2,
      *> §2014:14.8.1.1, §2002:14.7.1.1) and the CALL is legal. The
      *> called program stores 42,5, edited with the string "#".
      *> Fails if the PICTURE character-strings are compared as they
      *> are written: the CALL is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRTU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "%"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM C8BRTY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PRICE TYPEDEF STRONG.
           05  AMOUNT PIC %%9,9.
       01  A TYPE PRICE.
       01  X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL C8BRTY USING A
           MOVE AMOUNT OF A TO X
           DISPLAY "[" X "]"
           STOP RUN.
       END PROGRAM C8BRTU.
