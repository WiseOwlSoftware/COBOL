      *>--- conformance-case
      *> id: 2014-FMT-12_3_6_1
      *> rules: [2014-FMT-12.3.6.1]
      *> accept: [2014]
      *> requires: [2014-A.3-19, 2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.1 (SPECIAL-NAMES paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF023.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-1 NATIVE
           ALPHABET AL-2 NATIONAL IS NATIVE
           ALPHABET AL-3 FOR NATIONAL NATIVE
           CURRENCY IS "F"
           CURRENCY "U"
           DECIMAL-POINT COMMA
           LOCALE LOC-1 "en_US"
           SWITCH-1 ON SW1-ON OFF SW1-OFF
           SWITCH-2 IS SW2 ON IS SW2-ON OFF IS SW2-OFF
           C01 TOP-PAGE
           CONSOLE CONS
           SYMBOLIC SYM-S 116
           ORDER TABLE ORD-1 "ISO14651_2010_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 E PIC FFF9.
       01 E2 PIC UUU9.
       01 D PIC 9,9.
       01 S1 PIC X(3) VALUE "ON ".
       01 S2 PIC X(3) VALUE "ON ".
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW2 TO OFF
           MOVE SYM-S TO X
           MOVE 5 TO E
           MOVE 7 TO E2
           MOVE 1,5 TO D
           IF SW1-OFF MOVE "OFF" TO S1 END-IF
           IF SW2-OFF MOVE "OFF" TO S2 END-IF
           DISPLAY X "|" E "|" E2 "|" D "|" S1 "|" S2
           DISPLAY "mnem" UPON CONS
           STOP RUN.
