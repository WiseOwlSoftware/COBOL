      *>--- conformance-case
      *> id: GR-8_4_3_5_4-7
      *> rules: [GR-8.4.3.5.4-7, 2014-GR-8.4.2.5.3-7,
      *>    2002-GR-8.4.2.5.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.4 GR7 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.3.5.4 GR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-V PIC 99.
       PROCEDURE DIVISION RETURNING LS-V.
           MOVE 42 TO LS-V
           GOBACK.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE BASE.
       01 N PIC 99 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       >>TURN EC-OO-CONFORMANCE CHECKING ON
           INVOKE CNT "New" RETURNING R
           INVOKE R AS UNIVERSAL "GETVAL" RETURNING N
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY "EXCEPTION"
           END-IF
           MOVE N TO N-E
           DISPLAY N-E
           GOBACK.
       END PROGRAM MAINP.
