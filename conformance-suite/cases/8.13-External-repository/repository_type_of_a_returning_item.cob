      *>--- conformance-case
      *> id: repository_type_of_a_returning_item
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1,
      *>    SR-14.8.3.2-p2, 2014-SR-14.8.2.1-p2,
      *>    2002-SR-14.7.2.1-p2]
      *> accept: {from: 2002}
      *> files: [C8BRTR.cbl]
      *> compilations: ["C8BRTR.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1 (§2014:8.13 p1, §2002:8.13 p2): the external
      *> repository has the "type declarations required for the
      *> description of parameters and returning items".
      *> C8BRTR is compiled first, with the update asked for. Its
      *> returning item is of the strong type PRICE. "If either of the
      *> operands is a strongly-typed group item, both shall be of the
      *> same type" (§2023:14.8.3.2, §2014:14.8.2.1, §2002:14.7.2.1).
      *> The receiving item is of the type PRICE, declared here with
      *> the same name and the same items. The called program returns
      *> 42,5, edited with its currency string "#".
      *> Fails if the types are not the same one for the compiler,
      *> which refuses the CALL.
      *> The control of the test
      *> repository-type-of-a-returning-item-of-another-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM C8BRTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PRICE TYPEDEF STRONG.
           05  AMOUNT PIC $$9,9.
       01  A TYPE PRICE.
       01  X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL C8BRTR RETURNING A
           MOVE AMOUNT OF A TO X
           DISPLAY "[" X "]"
           STOP RUN.
       END PROGRAM C8BRRM.
