      *>--- conformance-case
      *> id: repository_type_of_a_parameter
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p1, 2014-GR-8.13-p1,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2,
      *>    2002-SR-14.7.1.1-p2, 2002-GR-8.13-p2]
      *> accept: {from: 2002}
      *> files: [C8BRTY.cbl]
      *> compilations: ["C8BRTY.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1: the external repository has the "type
      *> declarations required for the description of parameters and
      *> returning items", "whether the DECIMAL-POINT IS COMMA clause
      *> is specified in the source unit" and "any currency symbols
      *> and their corresponding currency strings defined in the
      *> source unit".
      *> C8BRTY is compiled first, with the update asked for. Its
      *> parameter is of the strong type PRICE, a PICTURE with a
      *> currency symbol and a decimal comma. This program takes the
      *> details of C8BRTY from the repository (§2023:12.3.8.4 GR10c)
      *> and passes an item of the same type: "If either the formal
      *> parameter or the corresponding argument is a strongly-typed
      *> group item, both shall be of the same type" (§2023:14.8.2.2,
      *> §2014:14.8.1.1, §2002:14.7.1.1). The called program stores
      *> 42,5, edited with its currency string "#".
      *> Fails if the types are not the same one for the compiler,
      *> which refuses the CALL. The three controlled tests
      *> repository-type-of-another-name,
      *> repository-currency-string-differs and
      *> repository-decimal-point-differs show that each fact is
      *> there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRTM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM C8BRTY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PRICE TYPEDEF STRONG.
           05  AMOUNT PIC $$9,9.
       01  A TYPE PRICE.
       01  X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL C8BRTY USING A
           MOVE AMOUNT OF A TO X
           DISPLAY "[" X "]"
           STOP RUN.
       END PROGRAM C8BRTM.
