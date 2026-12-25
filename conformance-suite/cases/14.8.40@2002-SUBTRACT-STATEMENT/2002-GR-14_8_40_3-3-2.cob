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
      *> The pair K is 10**30 - .001, which has 33 digits. Standard
      *> arithmetic keeps 32 of them (§2002:8.8.1.3.2) and rounds to 31
      *> before the store (§2002:8.8.1.3.1.3): 10**30, so K keeps its
      *> value. An exact subtraction, truncated into K, gives thirty
      *> nines.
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
           05  K       PIC V999 VALUE .001.
       01  B.
           05  X       PIC 99 VALUE 50.
           05  Y       PIC 99 VALUE 12.
           05  W       PIC 99 VALUE 09.
           05  K       PIC 9(31)
                       VALUE 1000000000000000000000000000000.
       01  X-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       01  W-E1 PIC Z9.
       01  X-E2 PIC Z9.
       01  Y-E2 PIC Z9.
       01  Z-E1 PIC Z9.
       01  K-E1 PIC Z(30)9.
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
           MOVE K OF B TO K-E1
           DISPLAY "BK=" K-E1.
           STOP RUN.
