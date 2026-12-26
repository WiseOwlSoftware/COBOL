      *>--- conformance-case
      *> id: returning-aligned-on-the-sender-alone
      *> rules: [SR-14.8.3.3-p2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-14_8_3_3-p2-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3: the receiving operand "shall have the same"
      *> ALIGN clause as a sending operand that is not an object
      *> reference. Here the returning item of the called program is
      *> described with ALIGNED and the receiving item is not; in
      *> SR-14_8_3_3-p2 the receiving item alone has the clause.
      *> Fails if only an ALIGNED clause of the receiving item is looked
      *> for in the sending one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETALSND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "RETALSNDS" AS NESTED RETURNING W
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETALSNDS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 1(8) USAGE BIT ALIGNED.
       PROCEDURE DIVISION RETURNING R.
       S-P.
           GOBACK.
       END PROGRAM RETALSNDS.
       END PROGRAM RETALSND.
