      *>--- conformance-case
      *> id: pb5525-relative-not-at-end-85-control
      *> rules: [1985-SR-VIII.4.5.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5525-relative-not-at-end-85: the READ has the
      *> NEXT phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5525RELNAEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "PB5525RN"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FILE-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       FILE-ERR-PARA.
           DISPLAY "FILE ERROR".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO REL-KEY.
           MOVE "AAAA" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W1 ERR".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE NEXT RECORD
               NOT AT END DISPLAY REL-REC.
           CLOSE REL-FILE.
           STOP RUN.
