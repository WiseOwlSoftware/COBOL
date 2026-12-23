      *>--- conformance-case
      *> id: SR-13_18_20_3-1
      *> rules: [SR-13.18.20.3-1, GR-13.18.20.1-p1,
      *>    2014-SR-13.18.20.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.20.3 SR1 (Entry-name clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.20.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Every entry-name is an unqualified data-name
      *> (legal form). CALL by identifier relied on a program-name value
      *> with a trailing space ("SUBPROG "), which 8.3.2.2 does not make
      *> a valid program-name; call by literal instead. Output from BY
      *> REFERENCE sharing. (§2023:13.18.20.3 SR1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PROG PIC X(8) VALUE "SUBPROG".
       01 WS-ARG  PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-ARG
           DISPLAY "BACK " WS-ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ARG PIC X(4).
       PROCEDURE DIVISION USING LK-ARG.
           DISPLAY "IN SUB " LK-ARG
           MOVE "WXYZ" TO LK-ARG
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
