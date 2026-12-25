      *>--- conformance-case
      *> id: suite14_method_signature_locale_clause
      *> rules: [GR-9.3.5.3-5, 2014-GR-9.3.5.2-5]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:9.3.5.3 GR5, §2014:9.3.5.2 GR5: the method resolution
      *> signature contains the LOCALE clause. The method takes an
      *> item edited by the locale the class calls LC. In the first
      *> program the name LP stands for the same locale: the item
      *> matches. In the second one LC stands for the other locale:
      *> the same PICTURE clause is another picture, and the
      *> invocation fails, with EC-OO-METHOD where the signature
      *> selects the method and with EC-OO-UNIVERSAL where parametric
      *> polymorphism, an optional feature, is not provided. EC-OO
      *> takes both. The edited text is the locale's and is not shown.
      *> NUM-IT takes PIC 9(3), without a LOCALE phrase: the second
      *> program, whose LOCALE clause differs from that of the class,
      *> matches it. Fails if the clauses of the two source elements
      *> are compared, not the LOCALE phrases of the items.
       >>TURN EC-OO-METHOD EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. PLSHOWER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LC IS SUITE-LOCALE.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $Z9.99 LOCALE IS LC SIZE IS 20.
       PROCEDURE DIVISION USING P.
           DISPLAY "INVOKED"
           GOBACK.
       END METHOD SHOW-IT.
       IDENTIFICATION DIVISION.
       METHOD-ID. NUM-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING P.
           IF P = 7 DISPLAY "NUMBER".
           GOBACK.
       END METHOD NUM-IT.
       END OBJECT.
       END CLASS PLSHOWER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLSAMEL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LP IS SUITE-LOCALE.
       REPOSITORY.
           CLASS PLSHOWER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 A PIC $Z9.99 LOCALE IS LP SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PLSHOWER "New" RETURNING U-REF
           MOVE 12.5 TO A
           INVOKE U-REF "SHOW-IT" USING A
           CALL "PLOTHERL"
           STOP RUN.
       END PROGRAM PLSAMEL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLOTHERL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LC IS SUITE-LOCALE-2.
       REPOSITORY.
           CLASS PLSHOWER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 N PIC 9(3) VALUE 7.
       01 A PIC $Z9.99 LOCALE IS LC SIZE IS 20.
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
           INVOKE PLSHOWER "New" RETURNING U-REF
           INVOKE U-REF "NUM-IT" USING N
           MOVE 12.5 TO A
           INVOKE U-REF "SHOW-IT" USING A
           DISPLAY "MATCHED"
           STOP RUN.
       END PROGRAM PLOTHERL.
