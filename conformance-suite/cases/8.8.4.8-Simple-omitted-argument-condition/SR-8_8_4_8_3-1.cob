      *>--- conformance-case
      *> id: SR-8_8_4_8_3-1
      *> rules: [SR-8.8.4.8.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.8.3 SR1 (Simple omitted argument condition). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:8.8.4.8.3
      *> SR1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBP" USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL P.
           IF P IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GIVEN " P
           END-IF
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
