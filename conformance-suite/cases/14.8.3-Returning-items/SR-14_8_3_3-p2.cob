      *>--- conformance-case
      *> id: SR-14_8_3_3-p2
      *> rules: [SR-14.8.3.3-p2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-14_8_3_3-p2-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: the receiving operand shall have the same ALIGN clause
      *> as a sending operand that is no object reference. Only the
      *> receiving item has ALIGNED. The control removes it. Fails if
      *> the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 1(8) USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
       MAIN.
<<         CALL "RETALIGNS" AS NESTED RETURNING W
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETALIGNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM RETALIGNS.
       END PROGRAM RETALIGN.
