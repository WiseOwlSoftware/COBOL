      *>--- conformance-case
      *> id: pb9100_goback_returning_counter
      *> rules: [GR-8.4.3.14.4-1, 2014-GR-8.4.2.14.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. GOBACK RETURNING is an extension of WiseOwl
      *> COBOL: it moves the operand to the item of the RETURNING
      *> phrase of the procedure division header. A counter is a
      *> sending operand as an integer data item is. After the OPEN,
      *> LINAGE-COUNTER is 1, and a WRITE without ADVANCING adds 1
      *> (§2014:13.18.34.3 GR7c), so the called program returns 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9100G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB9100GC" RETURNING N
           DISPLAY "RETURNED " N
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9100GC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "pb9100gc.prn".
       DATA DIVISION.
       FILE SECTION.
       FD  PRF LINAGE IS 20 LINES.
       01  PRR PIC X(10).
       LINKAGE SECTION.
       01  R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-PARA.
           OPEN OUTPUT PRF
           MOVE "A" TO PRR
           WRITE PRR
           GOBACK RETURNING LINAGE-COUNTER.
       END PROGRAM PB9100GC.
       END PROGRAM PB9100G.
