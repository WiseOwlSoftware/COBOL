      *>--- conformance-case
      *> id: SR-7_2_4_3-6
      *> rules: [SR-7.2.4.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR6 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if a partial-word-2 of one text-word or of none is
      *> refused, or the matched characters stay.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLPW2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           REPLACE LEADING ==AA-== BY ==BB-==
                   LEADING ==ZZ-== BY ====.
       01 BB-ITEM PIC X(3) VALUE "ONE".
       01 WORD-Y  PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
           DISPLAY AA-ITEM
           DISPLAY ZZ-WORD-Y
           STOP RUN.
