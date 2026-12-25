      *>--- conformance-case
      *> id: GR-14_9_39_4-32
      *> rules: [GR-14.9.39.4-32, 2014-GR-14.9.35.3-32,
      *>    2014-FMT-14.9.35.1, SR-14.9.39.3-31, SR-14.9.39.3-32,
      *>    2014-SR-14.9.35.2-32,
      *>    2014-SR-14.9.35.2-31]
      *> accept: {from: 2014}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR32 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the SET statement's numeric-content form is
      *> Format 15, SET CONTENT OF identifier-14 TO ... (§2023:14.9.39.2
      *> Format 15); without CONTENT OF the word is a reserved word
      *> where an identifier is required.
      *> C is binary and D packed-decimal: the value farthest from zero
      *> their PICTURE permits is 9999 and 99999. Fails if the item is
      *> filled to the capacity of its storage instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETFFZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(3) VALUE -5.
       01 B  PIC 9(3)V99 VALUE 1.
       01 EA PIC +999.
       01 EB PIC 999.99.
       01 C  PIC S9(4) USAGE BINARY VALUE 1.
       01 D  PIC 9(5) USAGE PACKED-DECIMAL VALUE 1.
       01 EC-C PIC +9(6).
       PROCEDURE DIVISION.
           SET CONTENT OF A TO FARTHEST-FROM-ZERO
           SET CONTENT OF B TO FARTHEST-FROM-ZERO
           MOVE A TO EA
           MOVE B TO EB
           DISPLAY EA
           DISPLAY EB
           IF A = 999
              DISPLAY "A POSITIVE MAX"
           ELSE
              DISPLAY "A WRONG"
           END-IF
           SET CONTENT OF C D TO FARTHEST-FROM-ZERO
           MOVE C TO EC-C
           DISPLAY "BINARY " EC-C
           MOVE D TO EC-C
           DISPLAY "PACKED " EC-C
           STOP RUN.
