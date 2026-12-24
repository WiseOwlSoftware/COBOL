      *>--- conformance-case
      *> id: SR-13_18_18_3-2
      *> rules: [SR-13.18.18.3-2, DOC-A.4.14-1, DOC-A.4.14-3,
      *>    DOC-A.4.14-9]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR2 (DESTINATION clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.18.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DESTOK.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 IN-REC.
000600    05 IN-NUM PIC 9(3) DESTINATION OUT-NUM.
000700    05 IN-TXT PIC X(4) DESTINATION OUT-TXT.
000800 01 OUT-AREA.
000900    05 OUT-NUM PIC 9(3) VALUE 0.
001000    05 OUT-TXT PIC X(4) VALUE SPACES.
001100 01 STAT-AREA.
001200    05 NUM-STAT PIC X VALUE SPACE
001300       VALIDATE-STATUS IS "Y" WHEN NO ERROR ON FORMAT
001400       FOR IN-NUM.
       01  OUT-NUM-E PIC ZZ9.
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     MOVE "123ABCD" TO IN-REC
001800     VALIDATE IN-REC
           MOVE OUT-NUM TO OUT-NUM-E
001900     DISPLAY OUT-NUM-E
002000     DISPLAY OUT-TXT
002100     STOP RUN.
