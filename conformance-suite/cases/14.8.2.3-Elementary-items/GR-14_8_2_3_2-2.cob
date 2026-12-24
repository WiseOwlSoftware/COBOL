      *>--- conformance-case
      *> id: GR-14_8_2_3_2-2
      *> rules: [GR-14.8.2.3.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Fails if the argument with the same description as the
      *> formal parameter is refused.
      *> §2023:14.8.2.3.2 GR2 (Elementary items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.8.2.3.2 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       PROCEDURE DIVISION.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. CHKF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LOBJ USAGE OBJECT REFERENCE IFACE.
       01 RES PIC X.
       PROCEDURE DIVISION USING LOBJ RETURNING RES.
           IF LOBJ = NULL
               MOVE "Y" TO RES
           ELSE
               MOVE "N" TO RES
           END-IF
           GOBACK.
       END FUNCTION CHKF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE
           FUNCTION CHKF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE IFACE.
       01 X-RES PIC X.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           MOVE FUNCTION CHKF(OBJ) TO X-RES
           DISPLAY "NULL " X-RES
           STOP RUN.
       END PROGRAM MAINP.
