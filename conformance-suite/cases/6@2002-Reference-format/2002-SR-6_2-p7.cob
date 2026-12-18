      *>--- conformance-case
      *> id: 2002-SR-6_2-p7
      *> rules: [2002-SR-6.2-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p7 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INDAREA.
000300 PROCEDURE DIVISION.
000400*    DISPLAY "COMMENT LINE EXECUTED".
000500     DISPLAY "LINE ONE".
000600/    DISPLAY "SLASH LINE EXECUTED".
000700     DISPLAY "LINE TWO".
000800     STOP RUN.
