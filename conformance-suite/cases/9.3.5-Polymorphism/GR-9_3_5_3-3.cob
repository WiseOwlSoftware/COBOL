      *>--- conformance-case
      *> id: GR-9_3_5_3-3
      *> rules: [GR-9.3.5.3-3, 2014-GR-9.3.5.2-3, GR-9.3.6-L3.3, 2014-GR-9.3.6-L3.3,
      *>    GR-14.8.1-p2, GR-12.3.7.4-1]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:9.3.5.3 GR3, §2014:9.3.5.2 GR3: the method resolution
      *> signature contains the DECIMAL-POINT IS COMMA clause. "Comma
      *> picture symbols match if and only if the DECIMAL-POINT IS
      *> COMMA clause is in effect for both the activating and the
      *> activated runtime elements or for neither of them"
      *> (§2023:14.8.2.3.2).
      *> The class has the clause and its method takes PIC Z9,99. The
      *> first program has it as well: the argument matches. The
      *> second one has it not: the same characters Z9,99 are another
      *> picture, and the invocation fails, with EC-OO-METHOD where
      *> the signature selects the method and with EC-OO-UNIVERSAL
      *> where parametric polymorphism, an optional feature, is not
      *> provided. EC-OO takes both.
       >>TURN EC-OO-METHOD EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. Shower INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC Z9,99.
       PROCEDURE DIVISION USING P.
           DISPLAY "SHOW " P
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS Shower.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WITHCOMMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS Shower.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 A PIC Z9,99.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE Shower "New" RETURNING U
           MOVE 12,34 TO A
           INVOKE U "SHOW" USING A
           CALL "NOCOMMA"
           STOP RUN.
       END PROGRAM WITHCOMMA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOCOMMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Shower.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 A PIC Z9,99.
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
           INVOKE Shower "New" RETURNING U
           MOVE 1234 TO A
           INVOKE U "SHOW" USING A
           DISPLAY "MATCHED"
           STOP RUN.
       END PROGRAM NOCOMMA.
