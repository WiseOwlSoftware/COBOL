      *>--- conformance-case
      *> id: GR-11_6_4-1
      *> rules: [GR-11.6.4-1, GR-12.3.1-p1, FMT-11.6.2, FMT-10.6.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.6.4 GR1 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.6.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE-A AS "ExtIface".
       PROCEDURE DIVISION.
       METHOD-ID. GET-VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       END METHOD GET-VAL.
       END INTERFACE IFACE-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE MY-IF AS "ExtIface".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE MY-IF.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           IF OBJ = NULL
               DISPLAY "NULL REF"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
