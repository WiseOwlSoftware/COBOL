      *>--- conformance-case
      *> id: 2002-GR-14_8_40_3-3-2
      *> rules: [2002-GR-14.8.40.3-3, 2014-GR-14.9.40.3-3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.40.3 GR3 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCORR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  X       PIC 99 VALUE 30.
           05  Y       PIC 99 VALUE 05.
           05  Z       PIC 99 VALUE 07.
       01  B.
           05  X       PIC 99 VALUE 50.
           05  Y       PIC 99 VALUE 12.
           05  W       PIC 99 VALUE 09.
       01  X-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       01  W-E1 PIC Z9.
       01  X-E2 PIC Z9.
       01  Y-E2 PIC Z9.
       01  Z-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT CORRESPONDING A FROM B.
           MOVE X OF B TO X-E1
           DISPLAY "BX=" X-E1.
           MOVE Y OF B TO Y-E1
           DISPLAY "BY=" Y-E1.
           MOVE W OF B TO W-E1
           DISPLAY "BW=" W-E1.
           MOVE X OF A TO X-E2
           DISPLAY "AX=" X-E2.
           MOVE Y OF A TO Y-E2
           DISPLAY "AY=" Y-E2.
           MOVE Z OF A TO Z-E1
           DISPLAY "AZ=" Z-E1.
           STOP RUN.
