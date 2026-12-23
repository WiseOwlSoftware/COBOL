      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-5
      *> rules: [2002-SR-8.4.2.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR5 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMITFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-1 PIC X.
       01 RES PIC X(7).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL ARG-1
           RETURNING RES.
           IF ARG-1 IS OMITTED
               MOVE "OMITTED" TO RES
           ELSE
               MOVE "PRESENT" TO RES
           END-IF
           GOBACK.
       END FUNCTION OMITFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMITTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OMITFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-R PIC X(7) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION OMITFN(OMITTED) TO WS-R
           DISPLAY WS-R
           MOVE FUNCTION OMITFN(WS-A) TO WS-R
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM OMITTST.
