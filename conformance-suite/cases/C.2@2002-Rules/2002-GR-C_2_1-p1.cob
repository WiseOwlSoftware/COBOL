      *>--- conformance-case
      *> id: 2002-GR-C_2_1-p1
      *> rules: [2002-GR-C.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: Must a 2002
      *> compiler accept user-defined words containing extended letters
      *> from the TR 10176 Annex A list (e.g. accented Latin or
      *> combining marks of level 2), or is that left to the
      *> implementor? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IDCHARS.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 total-amount PIC 9(3) VALUE 12.
000600 01 Abc-Xyz PIC X(5) VALUE "HELLO".
000700 PROCEDURE DIVISION.
000800 main-para.
000900     ADD 30 TO TOTAL-AMOUNT
001000     DISPLAY total-amount
001100     MOVE "WORLD" TO abc-xyz
001200     DISPLAY ABC-XYZ
001300     STOP RUN.
