*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1368-constant-from-after-define-off
*> rules: [GR-7.3.11.4-2, SR-13.10.3-8]
*> portable: unverified
*>---
      *> 7.3.11.4 GR2: following a DEFINE with the OFF phrase the name "shall not be used except in a defined
      *> condition"; 13.10.3 SR8: compilation-variable-name-1 "shall be a compilation-variable-name for which the
      *> defined condition is currently true" - FROM X after >>DEFINE X OFF is refused (kb/Work PB1368).
       >>DEFINE X AS 1
       >>DEFINE X OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT FROM X.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1366-define-name-is-directive-word-exception-name
*> rules: [SR-7.3.11.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.3 SR1 (cite.py --check 7.3.11.3 "Compilation-variable-name-1 shall not be the same as a
*> compiler-directive word." -> OK 1)); 8.12 lists the words (cite.py --check 8.12 "The following words are reserved in
*> compiler directives" -> OK) and reserves every exception-name of 14.6.13.1 in the context of compiler directives;
*> 7.3.3 SR9 reserves IMP. kb/Work PB1366. Fixed form.
*> `>>DEFINE EC-SIZE AS 1` names a compiler-directive word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1366N04.
       PROCEDURE DIVISION.
       >>DEFINE EC-SIZE AS 1
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1366-define-name-is-directive-word-listing
*> rules: [SR-7.3.11.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.3 SR1 (cite.py --check 7.3.11.3 "Compilation-variable-name-1 shall not be the same as a
*> compiler-directive word." -> OK 1)); 8.12 lists the words (cite.py --check 8.12 "The following words are reserved in
*> compiler directives" -> OK) and reserves every exception-name of 14.6.13.1 in the context of compiler directives;
*> 7.3.3 SR9 reserves IMP. kb/Work PB1366. Fixed form.
*> `>>DEFINE LISTING AS 1` names a compiler-directive word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1366N02.
       PROCEDURE DIVISION.
       >>DEFINE LISTING AS 1
           DISPLAY "A".
           STOP RUN.
