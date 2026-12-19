      *>--- conformance-case
      *> id: SR-8_4_3_2_3-7
      *> rules: [SR-8.4.3.2.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR7 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.8.4.8.4 GR1a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNOPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC X(3).
       01 RES PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL ARG1 RETURNING RES.
           IF ARG1 IS OMITTED
               MOVE "OMT" TO RES
           ELSE
               MOVE ARG1 TO RES
           END-IF
           GOBACK.
       END FUNCTION FNOPT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNIDOMIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNOPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC X(3).
       01 WS-IN PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           MOVE FNOPT(OMITTED) TO WS-TXT
           DISPLAY WS-TXT
           MOVE FNOPT(WS-IN) TO WS-TXT
           DISPLAY WS-TXT
           STOP RUN.
       END PROGRAM FNIDOMIT.
