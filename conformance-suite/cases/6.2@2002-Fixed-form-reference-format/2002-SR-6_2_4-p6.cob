      *>--- conformance-case
      *> id: 2002-SR-6_2_4-p6
      *> rules: [2002-SR-6.2.4-p6]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-6_2_4-p6-control
      *> source-format: fixed
      *>---
      *> §2002:6.2.4 p6 (Fixed-form reference format). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL2685 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC N(60).
       PROCEDURE DIVISION.
           MOVE N"ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJK
<<    -    "LMN" TO WN.
           DISPLAY "DONE".
           STOP RUN.
