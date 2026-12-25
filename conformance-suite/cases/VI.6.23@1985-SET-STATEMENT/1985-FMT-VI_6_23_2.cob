      *>--- conformance-case
      *> id: 1985-FMT-VI_6_23_2
      *> rules: [1985-FMT-VI.6.23.2, 1985-GR-VI.6.23.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.2 (THE SET STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995). Formats 1,
      *> 2 and 4 are written; format 3 sets an external switch, which
      *> is "defined and named by the implementor" (§1985:C.2 item 5),
      *> so no portable test writes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 10 TIMES INDEXED BY IX IY.
       01  N PIC 99.
       01  M PIC 99 VALUE 2.
       01  FLAG PIC 9 VALUE 0.
           88  FLAG-ON VALUE 1.
       01  COLOR PIC X VALUE SPACE.
           88  RED VALUE "R" "S".
       01  N-E PIC Z9.
       01  FLAG-E PIC X.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           SET IX UP BY 2.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           SET IX DOWN BY 1.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           SET IY IX TO M.
           SET IX IY UP BY M.
           SET IY TO IX.
           SET IX DOWN BY 3.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY N-E.
           SET N TO IY.
           MOVE N TO N-E
           DISPLAY N-E.
           SET FLAG-ON RED TO TRUE.
           MOVE FLAG TO FLAG-E
           DISPLAY FLAG-E COLOR.
           STOP RUN.
