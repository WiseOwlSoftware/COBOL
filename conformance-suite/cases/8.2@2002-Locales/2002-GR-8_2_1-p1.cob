      *>--- conformance-case
      *> id: 2002-GR-8_2_1-p1
      *> rules: [2002-GR-8.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2.1 p1 (Locales). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does §8.2.1 p1 impose any requirement a program can observe, or
      *> does it only declare that the locale field names cited
      *> elsewhere are those of ISO/IEC 9945-2, leaving every output to
      *> other rules? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC X(80).
       01 WS-TIME PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE ("20020115") TO WS-DATE
           IF WS-DATE NOT = SPACES
               DISPLAY "LOCALE-DATE OK"
           ELSE
               DISPLAY "LOCALE-DATE EMPTY"
           END-IF
           MOVE FUNCTION LOCALE-TIME ("123000") TO WS-TIME
           IF WS-TIME NOT = SPACES
               DISPLAY "LOCALE-TIME OK"
           ELSE
               DISPLAY "LOCALE-TIME EMPTY"
           END-IF
           STOP RUN.
