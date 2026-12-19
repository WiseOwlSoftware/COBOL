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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> OMITTED appears only in Format 3 (program-prototype), which
      *> needs AS NESTED or AS program-prototype-name; Formats 1 and 2
      *> allow USING { identifier-2 } … only; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING OMITTED WS-B
           END-CALL
           CALL "SUBP" AS NESTED USING WS-A WS-B
           END-CALL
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
