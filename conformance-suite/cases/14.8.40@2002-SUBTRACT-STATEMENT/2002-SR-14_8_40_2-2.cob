      *>--- conformance-case
      *> id: 2002-SR-14_8_40_2-2
      *> rules: [2002-SR-14.8.40.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.2 SR2 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 25.
       01 B PIC 9(3) VALUE 7.
       01 C PIC 9(3) VALUE 100.
       01 D PIC 9(3) VALUE 50.
       01 E PIC 9(3) VALUE 0.
       01  C-E PIC ZZ9.
       01  D-E PIC ZZ9.
       01  E-E PIC ZZ9.
       PROCEDURE DIVISION.
           SUBTRACT A B FROM C D.
           MOVE C TO C-E
           DISPLAY C-E.
           MOVE D TO D-E
           DISPLAY D-E.
           SUBTRACT B FROM A GIVING E.
           MOVE E TO E-E
           DISPLAY E-E.
           STOP RUN.
