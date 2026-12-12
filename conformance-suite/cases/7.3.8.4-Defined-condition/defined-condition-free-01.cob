*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1366-defined-condition-directive-word
*> rules: [SR-7.3.8.4.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.8.4.3 SR1 (cite.py --check 7.3.8.4.3 "Compilation-variable-name-1 shall not be the same as a
*> compiler-directive word." -> OK 1)): the same restriction on a defined condition. LISTING is a 8.12 word. kb/Work PB1366.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1366N06.
       PROCEDURE DIVISION.
       >>IF LISTING IS DEFINED
           DISPLAY "DEF".
       >>ELSE
           DISPLAY "UNDEF".
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1366-defined-condition-exception-name
*> rules: [SR-7.3.8.4.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 8.12: "all of the exception-names specified in 14.6.13.1, Exception conditions, are reserved in the
*> context of compiler directives" (cite.py --check 8.12 "are reserved in the context of compiler directives" -> OK), so an
*> exception-name cannot be a compilation-variable-name in a defined condition (7.3.8.4.3 SR1). kb/Work PB1366.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1366N07.
       PROCEDURE DIVISION.
       >>IF EC-SIZE IS NOT DEFINED
           DISPLAY "NOT".
       >>END-IF
           STOP RUN.
