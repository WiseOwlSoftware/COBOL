      *>--- conformance-case
      *> id: GR-8_8_4_8_4-1
      *> rules: [GR-8.8.4.8.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.8.4 GR1 (Simple omitted argument condition). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:8.8.4.8.4
      *> GR1a) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING OMITTED
           CALL "SUBP" AS NESTED USING WS-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL LX.
           IF LX IS OMITTED
              DISPLAY "OMITTED"
           ELSE
              DISPLAY "PRESENT " LX
           END-IF
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
