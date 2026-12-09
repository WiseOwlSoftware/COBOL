      *>--- conformance-case
      *> id: 1985-GR-VIII_4_5_4-12-use-85
      *> rules: [1985-GR-VIII.4.5.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_4_5_4-12, its main program alone. §1985:VIII.4.5.4 GR12: "Following the
      *> unsuccessful execution of a READ statement, the content of the associated record area is undefined and the file position
      *> indicator is set to indicate that no valid next record has been established." The READ that finds the file at its end (10, its
      *> AT END phrase runs) is unsuccessful, so the READ after it finds no valid next record (GR4a, §1985:VIII.4.5.4 GR4: "no valid
      *> next record has been established, execution of the READ statement is unsuccessful"), status 46, the one critical status of
      *> the run, shown by the USE procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to
      *> the implementor).
      *> §1985:VIII.4.5.4 GR12 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RD12U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-M ASSIGN TO "r85rd12m.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-M.
       01  RM-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RM-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-M.
       RM-ERR-1.
           DISPLAY "M-USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-1.
           OPEN OUTPUT REL-M.
           MOVE "AAAA" TO RM-REC.
           WRITE RM-REC.
           MOVE "BBBB" TO RM-REC.
           WRITE RM-REC.
           CLOSE REL-M.
           OPEN INPUT REL-M.
           READ REL-M RECORD AT END DISPLAY "M1 AT END".
           DISPLAY "M1 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M2 AT END".
           DISPLAY "M2 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M3 AT END " FS.
           MOVE "XX" TO FS.
           READ REL-M RECORD
               AT END DISPLAY "M4 AT END " FS
               NOT AT END DISPLAY "M4 NOT AT END " FS
           END-READ.
           DISPLAY "NOT REACHED".
           STOP RUN.
