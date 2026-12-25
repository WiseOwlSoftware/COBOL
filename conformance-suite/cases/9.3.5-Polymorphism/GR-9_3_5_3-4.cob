      *>--- conformance-case
      *> id: GR-9_3_5_3-4
      *> rules: [GR-9.3.5.3-4, 2014-GR-9.3.5.2-4, GR-9.3.6-L3.3, 2014-GR-9.3.6-L3.3]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:9.3.5.3 GR4, §2014:9.3.5.2 GR4: the method resolution
      *> signature contains the CURRENCY SIGN clause. "Currency
      *> symbols match if and only if the corresponding currency
      *> strings are the same" (§2023:14.8.2.3.2).
      *> The method takes PIC $$$9 with $ for the string EUR. In the
      *> first program the symbol U stands for EUR: UUU9 matches. In
      *> the second one $ stands for GBP: the same characters $$$9
      *> are another picture, and the invocation fails, with
      *> EC-OO-METHOD where the signature selects the method and with
      *> EC-OO-UNIVERSAL where parametric polymorphism, an optional
      *> feature, is not provided. EC-OO takes both.
       >>TURN EC-OO-METHOD EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. Shower INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $$$9.
       PROCEDURE DIVISION USING P.
           DISPLAY "SHOW " P
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS Shower.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EUROS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       REPOSITORY.
           CLASS Shower.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 A PIC UUU9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE Shower "New" RETURNING U-REF
           MOVE 123 TO A
           INVOKE U-REF "SHOW" USING A
           CALL "POUNDS"
           STOP RUN.
       END PROGRAM EUROS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POUNDS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS Shower.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 A PIC $$$9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-MATCH SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       NO-MATCH-P.
           DISPLAY "NO MATCH"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           INVOKE Shower "New" RETURNING U-REF
           MOVE 123 TO A
           INVOKE U-REF "SHOW" USING A
           DISPLAY "MATCHED"
           STOP RUN.
       END PROGRAM POUNDS.
