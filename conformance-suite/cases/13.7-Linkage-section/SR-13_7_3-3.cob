      *>--- conformance-case
      *> id: SR-13_7_3-3
      *> rules: [SR-13.7.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR3 (Linkage section). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.2.3 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 5.
       01 R PIC 9(3) VALUE 0.
       01  R-E PIC ZZ9.
       01  A-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING A RETURNING R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE A TO A-E
           DISPLAY A-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(3).
       01 RET PIC 9(3).
       PROCEDURE DIVISION USING P RETURNING RET.
           ADD 2 TO P
           COMPUTE RET = P + 100
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
