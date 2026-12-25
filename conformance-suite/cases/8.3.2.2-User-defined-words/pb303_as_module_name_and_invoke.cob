*>--- conformance-case
*> id: pb303_as_module_name_and_invoke
*> rules: [SR-8.3.2.2-L3.6, GR-8.3.2.2-L4.2, GR-11.7.4-1, GR-11.10.4-1,
*>    FMT-11.7.2, SR-8.3.2.2-p13, GR-8.3.2.2-p8]
*> accept: {from: 2023}
*> source-format: free
*>---
       *> kb/Work PB303 - the AS externalized-name phrase of a method and of a class.
       *>
       *> 1. INVOKE WS-OBJ "PB303MDX" reaches METHOD-ID PB303MD AS "PB303MDX".  ISO
       *>    14.9.23.2 gives INVOKE no WORD form for the method at all - only literal-1 or
       *>    identifier-2 - and 14.9.23.4 GR2 a) resolves that literal "as described in
       *>    8.3.2.2, User-defined words", i.e. against the externalized name.  The method
       *>    is therefore reachable ONLY under its AS literal, exactly as CALL is.
       *> 2. CLASS-ID PB303CL AS "PB303CLX" carries the phrase too (ISO 11.3.2), while the
       *>    object-class-name stays the word every reference uses (8.4.6.4), as the
       *>    OBJECT REFERENCE clause below does.  The REPOSITORY entry gives the
       *>    externalized name beside it (§2023:12.3.8.3 SR6a), so which class it names does
       *>    not rest on the implementor's rule for the word alone (§2023:12.3.8.4 GR6).

       IDENTIFICATION DIVISION.
       CLASS-ID. PB303CL AS "PB303CLX" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PB303MD AS "PB303MDX".
       PROCEDURE DIVISION.
       MD-P.
           DISPLAY "METHOD-VIA-AS-LITERAL".
           GOBACK.
       END METHOD PB303MD.
       END OBJECT.
       END CLASS PB303CL.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303MO AS "PB303MOX".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB303CL AS "PB303CLX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OBJ USAGE OBJECT REFERENCE PB303CL.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB303CL "NEW" RETURNING WS-OBJ.
           INVOKE WS-OBJ "PB303MDX".
           STOP RUN.
       END PROGRAM PB303MO.
