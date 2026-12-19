      *>--- conformance-case
      *> id: 2002-GR-13_16_31_3-2-legal
      *> rules: [2002-GR-13.16.31.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.3 GR2 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W-COUNT PIC 9(2) VALUE 7.
       01  REC.
           05  PART-A PIC X(3) VALUE "ABC".
           05  PART-B PIC X(3) VALUE "DEF".
       66  BOTH-PARTS RENAMES PART-A THRU PART-B.
       01  ANSWER-FLAG PIC X VALUE "Y".
           88  IS-YES VALUE "Y".
           88  IS-NO VALUE "N".
       01  W-COUNT-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE W-COUNT TO W-COUNT-E
           DISPLAY W-COUNT-E
           DISPLAY BOTH-PARTS
           IF IS-YES
               DISPLAY "YES"
           ELSE
               DISPLAY "NO"
           END-IF
           SET IS-NO TO TRUE
           DISPLAY ANSWER-FLAG
           STOP RUN.
