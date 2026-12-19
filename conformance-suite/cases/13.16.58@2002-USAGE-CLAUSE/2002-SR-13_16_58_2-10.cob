      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-10
      *> rules: [2002-SR-13.16.58.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR10 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR10TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PTR  USAGE POINTER.
       01  WS-IDX  USAGE INDEX.
       01  WS-CODE PIC X VALUE "A".
           88  CODE-A VALUE "A".
           88  CODE-B VALUE "B".
       01  WS-NUM  PIC 9 VALUE 3.
           88  NUM-LOW  VALUE 0 THRU 4.
           88  NUM-HIGH VALUE 5 THRU 9.
       01  WS-NUM-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF CODE-A
               DISPLAY "CODE-A TRUE"
           ELSE
               DISPLAY "CODE-A FALSE"
           END-IF
           SET CODE-B TO TRUE
           IF CODE-B
               DISPLAY "CODE-B TRUE " WS-CODE
           ELSE
               DISPLAY "CODE-B FALSE"
           END-IF
           IF NUM-LOW
               DISPLAY "NUM-LOW TRUE"
           END-IF
           SET NUM-HIGH TO TRUE
           IF NUM-HIGH
               MOVE WS-NUM TO WS-NUM-E
               DISPLAY "NUM-HIGH TRUE " WS-NUM-E
           END-IF
           SET WS-PTR TO NULL
           IF WS-PTR = NULL
               DISPLAY "PTR NULL"
           ELSE
               DISPLAY "PTR NOT NULL"
           END-IF
           STOP RUN.
