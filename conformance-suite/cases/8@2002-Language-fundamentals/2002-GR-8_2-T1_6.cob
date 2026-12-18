      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_6
      *> rules: [2002-GR-8.2-T1.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 6 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: What observable output does Table 1's
      *> LC_TIME row fix: which LC_TIME format must a 2002 run use, the
      *> default locale's or an implementor's, so a witness can show the
      *> expected formatted text? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTIME1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE("20240315") TO WS-DATE
           IF WS-DATE NOT = SPACES
               DISPLAY "LOCALE DATE FORMATTED"
           ELSE
               DISPLAY "LOCALE DATE BLANK"
           END-IF
           DISPLAY "END"
           STOP RUN.
