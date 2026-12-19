      *>--- conformance-case
      *> id: 2002-SR-14_8_46_2-5
      *> rules: [2002-SR-14.8.46.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.2 SR5 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VALSR5.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-REC.
000600    05 WS-NUM   PIC 9(3) VALUE 123.
000700    05 WS-TXT   PIC X(4) VALUE "ABCD".
       01  WS-NUM-E PIC ZZ9.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     VALIDATE WS-REC
           MOVE WS-NUM TO WS-NUM-E
001100     DISPLAY WS-NUM-E
001200     DISPLAY WS-TXT
001300     DISPLAY "DONE"
001400     STOP RUN.
