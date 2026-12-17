      *>--- conformance-case
      *> id: 2002-SR-8_1_1-p3
      *> rules: [2002-SR-8.1.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p3 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTCHR.
000300 PROCEDURE DIVISION.
000400* COMMENT CHARS: ~ ` ^ { } [ ] \ | @ # ? ! % & " ' _ $
000500     DISPLAY "OK". *> MORE: ~ ` ^ { } [ ] \ | @ # ? !
000600     STOP RUN.
