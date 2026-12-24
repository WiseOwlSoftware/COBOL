      *>--- conformance-case
      *> id: l1c34-strong-type-currency-string-differs
      *> rules: [GR-8.5.3.1-1, 2014-GR-8.5.3-1, 2002-GR-8.5.3-1,
      *>    GR-8.5.3.1-p6, 2014-GR-8.5.3-p6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The CALL
      *>    violates syntax rule 2 of 14.8.2.2"}
      *> control: one_currency_symbol_and_one_string_control
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 exception 1 (§2002:8.5.3 and §2014:8.5.3
      *> likewise): "Currency symbols match if and only if the
      *> corresponding currency strings are the same." The prototype
      *> and the definition of the called program give the symbol $ the
      *> string "#"; the caller has no CURRENCY SIGN clause, so that
      *> its symbol $ stands for the string "$". The symbols do not
      *> match, the two declarations of TC are not equivalent, and the
      *> strongly-typed argument is not of the type of the formal
      *> parameter, as "both shall be of the same type" asks
      *> (§2023:14.8.2.2 SR2). The marked CALL violates it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34IS IS PROTOTYPE.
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
       END PROGRAM L1C34IS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1C34IS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT PIC $$9.
       01  A TYPE TC.
       01  AX PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO AMT OF A
<<         CALL L1C34IS USING A
           MOVE AMT OF A TO AX
           DISPLAY "[" AX "]"
           STOP RUN.
       END PROGRAM L1C34I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34IS.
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
       END PROGRAM L1C34IS.
