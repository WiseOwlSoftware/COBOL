      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-21
      *> rules: [2002-SR-14.8.4.2-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR21 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "SUBP" USING OMITTED WS-B
           CALL "SUBP" USING WS-A WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(3).
       01 L2 PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL L1 L2.
           IF L1 IS OMITTED
               DISPLAY "L1 OMITTED"
           ELSE
               DISPLAY "L1 " L1
           END-IF
           DISPLAY "L2 " L2
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
