      *>--- conformance-case
      *> id: repository-type-of-another-name
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p1, 2014-GR-8.13-p1,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2,
      *>    GR-8.5.3.1-p6, 2014-GR-8.5.3-p6, 2002-GR-8.13-p2,
      *>    2002-GR-8.5.3-p6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its rules of conformance"}
      *> control: repository_type_of_a_parameter
      *> files: [C8BRTY.cbl]
      *> compilations: ["C8BRTY.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1: the external repository has the "type
      *> declarations required for the description of parameters and
      *> returning items".
      *> "If either the formal parameter or the corresponding argument
      *> is a strongly-typed group item, both shall be of the same
      *> type" (§2023:14.8.2.2, §2014:14.8.1.1, §2002:14.7.1.1).
      *> Two type declarations are equivalent when "they have the same
      *> type-name" and the same items (§2023:8.5.3.1, §2014:8.5.3,
      *> §2002:8.5.3). C8BRTY, compiled first with the update asked
      *> for, has a parameter of the type PRICE. The argument here has
      *> the same description, but its type is COSTS.
      *> Fails if the repository has the items of the parameter
      *> without its type: the CALL is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRTN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           PROGRAM C8BRTY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COSTS TYPEDEF STRONG.
           05  AMOUNT PIC $$9,9.
       01  A TYPE COSTS.
       01  X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL C8BRTY USING A
           MOVE AMOUNT OF A TO X
           DISPLAY "[" X "]"
           STOP RUN.
       END PROGRAM C8BRTN.
