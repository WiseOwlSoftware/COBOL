      *>--- conformance-case
      *> id: e85-rel-start-without-invalid-key
      *> rules: [1985-GR-VIII.4.7.4-7, 1985-FMT-VIII.4.7.2,
      *>    1985-SR-VIII.4.7.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.7.4 GR7: the transfer of control after a START
      *> "depends on the presence or absence of the optional INVALID
      *> KEY and NOT INVALID KEY phrases". The file holds records 1 and
      *> 2. START 1 and 2 have no INVALID KEY phrase and find no
      *> record: the USE procedure runs, the NOT INVALID KEY phrase of
      *> the second is ignored and control goes on after the statement
      *> (§1985:VIII.1.3.5 GR3). START 3, KEY > (the symbol of the
      *> general format), finds record 2 and runs its NOT INVALID KEY
      *> phrase and no USE procedure. The I-O status 23 is not
      *> critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A26.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "E85A26.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS LK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  LK PIC 99.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L.
       D1-P.
           DISPLAY "USE " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT L.
           MOVE 1 TO LK.
           MOVE "ONE1" TO R.
           WRITE R INVALID KEY DISPLAY "W1 INVALID".
           MOVE 2 TO LK.
           MOVE "TWO2" TO R.
           WRITE R INVALID KEY DISPLAY "W2 INVALID".
           CLOSE L.
           OPEN INPUT L.
           MOVE 9 TO LK.
           START L KEY = LK.
           DISPLAY "AFTER START 1".
           START L KEY > LK
               NOT INVALID KEY DISPLAY "START 2 NOT INVALID".
           DISPLAY "AFTER START 2".
           MOVE 1 TO LK.
           START L KEY > LK
               NOT INVALID KEY DISPLAY "START 3 NOT INVALID".
           DISPLAY "AFTER START 3".
           READ L NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "NEXT " R.
           CLOSE L.
           STOP RUN.
