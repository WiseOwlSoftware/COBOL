      *>--- conformance-case
      *> id: signature_clauses_of_the_invoking_program_alone
      *> rules: [GR-9.3.5.3-3, 2014-GR-9.3.5.2-3, GR-9.3.5.3-4,
      *>    2014-GR-9.3.5.2-4, GR-9.3.6-L3.3, 2014-GR-9.3.6-L3.3]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:9.3.5.3 GR3 and GR4 (§2014:9.3.5.2): the method
      *> resolution signature contains the DECIMAL-POINT IS COMMA and
      *> the CURRENCY SIGN clause. They act on picture symbols: "Comma
      *> picture symbols match if and only if the DECIMAL-POINT IS
      *> COMMA clause is in effect for both or for neither of these
      *> interfaces", "Currency symbols match if and only if the
      *> corresponding currency strings are the same" (§2023:9.3.6).
      *> The program has both clauses, the class has neither.
      *> M1 takes PIC 9(3), without a comma, period or currency symbol:
      *> the argument matches. M2 takes PIC Z9,99: the comma of the
      *> argument is a decimal point and that of the parameter is not,
      *> and the invocation fails, with EC-OO-METHOD where the
      *> signature selects the method and with EC-OO-UNIVERSAL where
      *> parametric polymorphism, an optional feature, is not provided.
      *> EC-OO takes both.
      *> Fails if the clauses themselves are compared (no line M1), or
      *> if the clause of the invoking program is looked for only when
      *> the class has it (M2 INVOKED).
       >>TURN EC-OO-METHOD EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. SIGPLAIN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING P.
           IF P = 7 DISPLAY "M1 INVOKED WITH 7".
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC Z9,99.
       PROCEDURE DIVISION USING P.
           DISPLAY "M2 INVOKED".
       END METHOD M2.
       END OBJECT.
       END CLASS SIGPLAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGBOTH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS SIGPLAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 N PIC 9(3) VALUE 7.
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
           INVOKE SIGPLAIN "New" RETURNING U-REF
           INVOKE U-REF "M1" USING N
           MOVE 12,34 TO A
           INVOKE U-REF "M2" USING A
           DISPLAY "MATCHED"
           STOP RUN.
       END PROGRAM SIGBOTH.
