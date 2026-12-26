      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_27-p1
      *> rules: [2002-GR-8.3.1.1.1.27-p1, 2014-GR-8.3.1.1.1.27-p1,
      *>    2014-GR-8.3.1.1.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.27 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words. SEC-A
      *> is a section-name: the program declares and uses it.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SECNAME.
000300 PROCEDURE DIVISION.
000400 MAIN-SEC SECTION.
000500 MAIN-PARA.
000600     PERFORM SEC-B
000700     PERFORM SEC-A
000800     PERFORM P1 OF SEC-B
000900     PERFORM P1 OF SEC-A
001000     STOP RUN.
001100 SEC-A SECTION.
001200 P1.
001300     DISPLAY "A1".
001400 P2.
001500     DISPLAY "A2".
001600 SEC-B SECTION.
001700 P1.
001800     DISPLAY "B1".
001900 P2.
002000     DISPLAY "B2".
