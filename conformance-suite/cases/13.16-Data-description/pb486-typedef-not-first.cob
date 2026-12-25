*>--- conformance-case
*> id: pb486-typedef-not-first
*> rules: [SR-13.16.3-4, 2014-SR-13.16.2-4, 2014-FMT-13.18.58.1,
*>    2002-SR-13.14.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb486-typedef-not-first-ok
*> source-format: free
*>---
      *> kb/Work PB486 - ISO 13.16.3 SR4 (cite.py OK): "If the TYPEDEF clause is
      *> specified, the data-name format of the entry-name clause shall also be
      *> specified and the TYPEDEF clause shall immediately follow the entry-name
      *> clause." Here TYPEDEF follows PICTURE (it used to compile and run).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB486TD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(4) IS TYPEDEF.  *> <<
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO V
           DISPLAY V
           STOP RUN.
