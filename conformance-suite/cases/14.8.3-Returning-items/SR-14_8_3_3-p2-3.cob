      *>--- conformance-case
      *> id: SR-14_8_3_3-p2-3
      *> rules: [2014-SR-14.8.2.2-p2, SR-14.8.3.3-p2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: SR-14_8_3_3-p2-3-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: the receiving operand shall have the same DYNAMIC LENGTH
      *> clause as a sending operand that is no object reference. Only
      *> the receiving item has it. The control removes it. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
<<         CALL "RETDYNS" AS NESTED RETURNING W
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETDYNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM RETDYNS.
       END PROGRAM RETDYN.
