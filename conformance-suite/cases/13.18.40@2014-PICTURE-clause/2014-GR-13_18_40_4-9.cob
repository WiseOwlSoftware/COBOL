      *>--- conformance-case
      *> id: 2014-GR-13_18_40_4-9
      *> rules: [2014-GR-13.18.40.4-9]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.4 GR9 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ER9P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE USA IS "en-US"
           LOCALE BRA IS "pt-BR"
           LOCALE SVE IS "sv-SE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC $9.99 LOCALE IS USA SIZE IS 10.
       01 B PIC $9.99 LOCALE IS BRA SIZE IS 10.
       01 S PIC $9.99 LOCALE IS SVE SIZE IS 10.
       PROCEDURE DIVISION.
           MOVE 1.5 TO U B S
           DISPLAY "U=[" U "]"
           DISPLAY "B=[" B "]"
           DISPLAY "S=[" S "]"
           STOP RUN.
