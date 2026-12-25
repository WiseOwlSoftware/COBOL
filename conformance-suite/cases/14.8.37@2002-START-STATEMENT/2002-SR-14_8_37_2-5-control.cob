      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-5-control
      *> rules: [2002-SR-14.8.37.2-5, 2014-SR-14.9.37.2-5,
      *>    SR-14.9.41.3-5, 1985-SR-VIII.4.7.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of 2002-SR-14_8_37_2-5: data-name-1 is the data item of
      *> the RELATIVE KEY clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REL-KEY PIC 9(4).
       01  WS-OTHER-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT REL-FILE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 1 TO WS-REL-KEY
           START REL-FILE KEY IS = WS-REL-KEY
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE REL-FILE
           DISPLAY "DONE"
           STOP RUN.
