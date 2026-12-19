      *>--- conformance-case
      *> id: GR-14_8_3_3-L2_3
      *> rules: [GR-14.8.3.3-L2.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 GRL2.3 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.8.3.3 GRL2.3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC ZZ,ZZ9.99.
       01 WS-V PIC 9(5)V99 VALUE 12345.67.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-V RETURNING WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMT PIC 9(5)V99.
       01 RES PIC ZZ,ZZ9.99.
       PROCEDURE DIVISION USING AMT RETURNING RES.
           MOVE AMT TO RES
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
