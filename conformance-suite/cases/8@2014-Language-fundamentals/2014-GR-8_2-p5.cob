      *>--- conformance-case
      *> id: 2014-GR-8_2-p5
      *> rules: [2014-GR-8.2-p5]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.2 p5 (Language fundamentals). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The current locale has effect only for compilation units using
      *> language features that reference a locale. PLAIN uses none: its
      *> comparisons, editing, class test and case conversion are the
      *> same after the locale of the run unit becomes es-ES and tr-TR.
      *> "a" follows "B" in the native sequence and precedes it in
      *> every locale; tr-TR maps "i" to a dotted capital.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOFEAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-ES IS "es-ES"
           LOCALE LOC-TR IS "tr-TR".
       PROCEDURE DIVISION.
           CALL "PLAIN"
           SET LOCALE LC_ALL TO LOC-ES
           CALL "PLAIN"
           SET LOCALE LC_ALL TO LOC-TR
           CALL "PLAIN"
           STOP RUN.
       END PROGRAM NOFEAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "a".
       01 B PIC X VALUE "B".
       01 M PIC $9.99.
       01 S PIC X(5) VALUE "ab cd".
       PROCEDURE DIVISION.
           IF A < B DISPLAY "a BEFORE B"
           ELSE DISPLAY "a AFTER B" END-IF
           MOVE 1.5 TO M
           DISPLAY M
           IF S IS ALPHABETIC DISPLAY "ALPHABETIC"
           ELSE DISPLAY "NOT ALPHABETIC" END-IF
           IF FUNCTION UPPER-CASE("i") = "I" DISPLAY "UPPER I"
           ELSE DISPLAY "UPPER DOTTED" END-IF
           EXIT PROGRAM.
       END PROGRAM PLAIN.
