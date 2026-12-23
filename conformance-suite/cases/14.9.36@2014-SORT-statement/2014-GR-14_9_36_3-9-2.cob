      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-9-2
      *> rules: [2014-GR-14.9.36.3-9, 2014-GR-14.9.36.3-12]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.3 GR9; §2014:14.9.36.3 GR12 (SORT statement). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR12C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U ASSIGN TO "U.DAT" FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       FD U.
       01 UR PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U. MOVE "A" TO UR. WRITE UR. CLOSE U.
           SORT SW ASCENDING KEY SR USING U OUTPUT PROCEDURE SHOW.
           STOP RUN.
       SHOW.
           OPEN INPUT U.
           DISPLAY "OPEN=" FS.
           CLOSE U.
           RETURN SW AT END CONTINUE NOT AT END DISPLAY SR
           END-RETURN.
