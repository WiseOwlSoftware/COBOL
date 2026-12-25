      *>--- conformance-case
      *> id: repository-decimal-point-differs
      *> rules: [GR-8.13-p1, 2002-GR-8.13-p1, 2014-GR-8.13-p1,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2,
      *>    GR-8.5.3.1-2, 2014-GR-8.5.3-2, 2002-GR-8.5.3-2,
      *>    2002-GR-8.13-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its rules of conformance"}
      *> control: repository_type_of_a_parameter
      *> files: [C8BRTY.cbl]
      *> compilations: ["C8BRTY.cbl update", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:8.13 p1: the external repository has the fact "whether
      *> the DECIMAL-POINT IS COMMA clause is specified in the source
      *> unit".
      *> "If either the formal parameter or the corresponding argument
      *> is a strongly-typed group item, both shall be of the same
      *> type" (§2023:14.8.2.2, §2014:14.8.1.1, §2002:14.7.1.1).
      *> In the comparison of two type declarations "Comma picture
      *> symbols match if and only if the DECIMAL-POINT IS COMMA
      *> clause is in effect for both or for neither of these type
      *> declarations" (§2023:8.5.3.1, §2014:8.5.3, §2002:8.5.3). The
      *> type declarations of this program and of C8BRTY, compiled
      *> first with the update asked for, are written alike, but the
      *> clause is in C8BRTY alone.
      *> Fails if the repository has the PICTURE character-string
      *> without that fact: the CALL is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BRTP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#" WITH PICTURE SYMBOL "$".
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
<<         CALL C8BRTY USING A
           MOVE AMOUNT OF A TO X
           DISPLAY "[" X "]"
           STOP RUN.
       END PROGRAM C8BRTP.
