      *>--- conformance-case
      *> id: 2002-GR-D_2_1-3
      *> rules: [2002-GR-D.2.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.2.1 GR3 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYRCASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ЖЯЁ PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY жяё.
           STOP RUN.
