      *>--- conformance-case
      *> id: 2002-GR-14_8_40_3-3
      *> rules: [2002-GR-14.8.40.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT CORRESPONDING A FROM B.
           DISPLAY "BX=" X OF B.
           DISPLAY "BY=" Y OF B.
           DISPLAY "BW=" W OF B.
           DISPLAY "AX=" X OF A.
           DISPLAY "AY=" Y OF A.
           DISPLAY "AZ=" Z OF A.
           STOP RUN.
