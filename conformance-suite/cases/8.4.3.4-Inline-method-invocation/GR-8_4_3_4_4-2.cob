      *>--- conformance-case
      *> id: GR-8_4_3_4_4-2
      *> rules: [GR-8.4.3.4.4-2, FMT-8.4.3.4.2,
      *>    2002-GR-8.4.2.4.3-2, 2014-GR-8.4.2.4.3-2,
      *>    2002-GR-14.5.12.1.5-T14.49, 2014-GR-14.6.12.1.5-T14.60,
      *>    GR-14.6.13.1.6-T13.85]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.4.4 GR2 (Inline method invocation). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.3.4.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INLEXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CLS.
       01 X PIC 99 VALUE 7.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NULL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       NULL-PARA.
           DISPLAY "DECL"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           SET OBJ TO NULL
           MOVE OBJ :: "GETX" TO X
           DISPLAY "NEXT"
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
       END PROGRAM INLEXC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           GOBACK.
       END METHOD GETX.
       END OBJECT.
       END CLASS CLS.
