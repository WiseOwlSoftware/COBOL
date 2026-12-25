      *>--- conformance-case
      *> id: GR-8_4_3_9_4-2
      *> rules: [GR-8.4.3.9.4-2, GR-8.3.2.2.23-p1, 2014-GR-8.4.2.9.3-2,
      *>    2014-FMT-10.7.1, FMT-10.7.2, 2014-GR-8.3.1.1.1.22-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.4 GR2 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.3.9.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Acct INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(5) VALUE ZERO.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY Amt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-IN PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE LS-IN.
           MOVE LS-IN TO WS-VAL.
       END METHOD.
       METHOD-ID. GetVal.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC 9(5).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE WS-VAL TO LS-OUT.
       END METHOD.
       END OBJECT.
       END CLASS Acct.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Acct
           PROPERTY Amt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Acct.
       01 W-OUT PIC 9(5).
       01  W-OUT-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           INVOKE Acct "NEW" RETURNING OBJ
           MOVE 12345 TO Amt OF OBJ
           INVOKE OBJ "GetVal" RETURNING W-OUT
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           MOVE 999 TO Amt OF OBJ
           INVOKE OBJ "GetVal" RETURNING W-OUT
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           STOP RUN.
       END PROGRAM PROPMAIN.
