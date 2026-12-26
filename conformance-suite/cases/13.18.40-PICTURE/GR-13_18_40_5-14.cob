      *>--- conformance-case
      *> id: GR-13_18_40_5-14
      *> rules: [GR-13.18.40.5-14, DOC-A.4.9-8,
      *>    2014-GR-13.18.40.4-14, 2002-GR-13.16.38.4-14,
      *>    2014-DOC-A.4.8-8, 2002-GR-13.16.38.3-15,
      *>    2014-GR-13.18.40.3-15, GR-13.18.40.4-16]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 GR14 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.40.5 GR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC        PIC 9(3) VALUE 5.
       01  EDT        PIC 999 LOCALE SIZE IS 20.
       PROCEDURE DIVISION.
           MOVE SRC TO EDT
           IF EDT(1:10) = SPACES
               DISPLAY "LEFT SPACE FILL"
           ELSE
               DISPLAY "NO LEFT SPACE FILL"
           END-IF
           IF EDT(20:1) NOT = SPACE
               DISPLAY "RIGHT JUSTIFIED"
           ELSE
               DISPLAY "NOT RIGHT JUSTIFIED"
           END-IF
           STOP RUN.
