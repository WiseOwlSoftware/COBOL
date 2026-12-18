      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_12-p1
      *> rules: [2002-GR-8.3.1.1.1.12-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.12 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * INTERFACE-NAME MYIFACE: AN INTERFACE GROUPING ONE PROTOTYPE
       IDENTIFICATION DIVISION.
       INTERFACE-ID. MYIFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       END METHOD GETVAL.
       END INTERFACE MYIFACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE MYIFACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE MYIFACE.
       PROCEDURE DIVISION.
           SET OREF TO NULL
           IF OREF = NULL
              DISPLAY "IFACE NULL"
           ELSE
              DISPLAY "IFACE NOT NULL"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM IFTEST.
