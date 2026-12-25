*>--- conformance-case
*> id: pb488-cond-var-strong-typedef
*> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24, 2002-SR-13.16.61.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb488-cond-var-strong-typedef-ok
*> source-format: free
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "... g) A type declaration described with the STRONG phrase, or a
*> group item subordinate to such a type declaration."
*>
*> The subject here is the type DECLARATION itself. kb/Work PB488 measured the condition-name being cloned
*> onto every TYPE reference site and evaluating there. TYPEDEF STRONG is a COBOL-2002 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-STRONG-TYPEDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
       88 T-COND VALUE "AB".  *> <<
          05 F1 PIC X(2).
       01 V TYPE T.
       PROCEDURE DIVISION.
           MOVE "AB" TO F1 OF V
           DISPLAY "OK"
           STOP RUN.
