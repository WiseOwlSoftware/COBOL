      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-6
      *> rules: [2002-SR-14.7.2.2-p2, 2014-SR-14.8.2.2-p2,
      *>    SR-14.8.3.3-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-14_8_3_3-p2-6-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: the receiving operand shall have the same USAGE clause
      *> as a sending operand that is no object reference. One item is
      *> binary and one is display. The control makes both display.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETUSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) USAGE COMP.
       PROCEDURE DIVISION.
       MAIN.
<<         CALL "RETUSGS" AS NESTED RETURNING W
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETUSGS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM RETUSGS.
       END PROGRAM RETUSG.
