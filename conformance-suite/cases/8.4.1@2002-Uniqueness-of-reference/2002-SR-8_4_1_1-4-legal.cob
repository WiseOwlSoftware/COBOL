      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-4-legal
      *> rules: [2002-SR-8.4.1.1-4, 2014-SR-8.4.1.1-4,
      *>    SR-8.4.2.2.1-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1 SR4 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> No TYPE clause references T-REC, so its FLD, CNT and
      *> condition-name IS-SET are no other definitions of the names
      *> (§2014:8.4.1.1 SR4, §2023:8.4.2.2.1 SR4). The IS-SET outside
      *> the type is true for WORLD.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. UNIQREF.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  T-REC TYPEDEF.
000600     05  FLD         PIC X(5).
               88  IS-SET  VALUE "OTHER".
000700     05  CNT         PIC 9(3).
000800 01  FLD             PIC X(5) VALUE "HELLO".
           88  IS-SET      VALUE "WORLD".
000900 01  CNT             PIC 9(3) VALUE 7.
       01  CNT-E PIC ZZ9.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     DISPLAY FLD
001300     ADD 5 TO CNT
           MOVE CNT TO CNT-E
001400     DISPLAY CNT-E
001500     MOVE "WORLD" TO FLD
001600     DISPLAY FLD
           IF IS-SET DISPLAY "SET" ELSE DISPLAY "NOT SET" END-IF
001700     STOP RUN.
