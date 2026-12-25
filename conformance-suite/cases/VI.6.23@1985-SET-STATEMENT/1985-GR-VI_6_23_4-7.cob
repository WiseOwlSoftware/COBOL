      *>--- conformance-case
      *> id: 1985-GR-VI_6_23_4-7
      *> rules: [1985-GR-VI.6.23.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.4 GR7 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "placed in the conditional variable according to the rules of
      *> the VALUE clause": AB in five positions is AB and three
      *> spaces. A compiler that stores only the characters of the
      *> literal leaves the asterisks.
      *> J is JUSTIFIED RIGHT: "Initialization is not affected by any
      *> BLANK WHEN ZERO or JUSTIFIED clause that may be specified"
      *> (§1985:VI.5.15.4 GR1c), so AB stands at the left. Fails if the
      *> literal is moved by the rules of the MOVE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTRUE.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC 9 VALUE 0.
           88  CODE-OK VALUE 5 3 7.
       01  WS-CODE-E PIC X.
       01  W PIC X(5) VALUE "*****".
           88  W-AB VALUE "AB" "CDE".
       01  J PIC X(5) JUSTIFIED RIGHT.
           88  J-AB VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CODE-OK TO TRUE.
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY "CODE=" WS-CODE-E.
           SET W-AB TO TRUE.
           DISPLAY "[" W "]".
           SET J-AB TO TRUE.
           DISPLAY "[" J "]".
           STOP RUN.
