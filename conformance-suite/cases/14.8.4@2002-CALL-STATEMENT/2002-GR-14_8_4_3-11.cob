      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-11
      *> rules: [2002-GR-14.8.4.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR11 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Formats 1 and 2 USING take only [BY REFERENCE|BY CONTENT]
      *> identifier-2; OMITTED is only in Format 3, which needs AS
      *> NESTED or AS program-prototype-name-1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 B PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING A OMITTED
           END-CALL
           CALL "SUBP" AS NESTED USING A B
           END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(3).
       01 P2 PIC X(3).
       PROCEDURE DIVISION USING P1 OPTIONAL P2.
           DISPLAY "P1 " P1
           IF P2 IS OMITTED
               DISPLAY "P2 OMITTED"
           ELSE
               DISPLAY "P2 " P2
           END-IF
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
