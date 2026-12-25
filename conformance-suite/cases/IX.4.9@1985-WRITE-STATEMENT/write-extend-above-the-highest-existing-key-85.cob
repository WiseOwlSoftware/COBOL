      *>--- conformance-case
      *> id: write-extend-above-the-highest-existing-key-85
      *> rules: [1985-GR-IX.4.9.4-14]
      *> accept: [85]
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.4 GR14: in the extend mode the first record
      *> released must have "a prime record key whose value is greater
      *> than the highest prime record key value existing in the file."
      *> One physical file has two SELECT entries. Through the dynamic
      *> one K009 is written first and K002 last, so the highest key of
      *> the file is not the key written last. Through the sequential
      *> one, open in the extend mode, K009 (equal to the highest key)
      *> is refused, and so is K005 (above the last key written, below
      *> the highest: I-O status 21); K010 is written. The file then
      *> holds K002, K009 and K010.
      *> A compiler that takes the key written last as the highest one
      *> writes K009 or K005; one that accepts an equal key fails at
      *> K009, of whose status only the first digit is asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21WEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYNF ASSIGN TO "M21WEXT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DY-KEY
               FILE STATUS IS ST.
           SELECT SEQF ASSIGN TO "M21WEXT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SQ-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  DYNF.
       01  DY-REC.
           05  DY-KEY PIC X(4).
           05  DY-V PIC X(3).
       FD  SEQF.
       01  SQ-REC.
           05  SQ-KEY PIC X(4).
           05  SQ-V PIC X(3).
       WORKING-STORAGE SECTION.
       01  ST.
           05  ST-1 PIC X.
           05  ST-2 PIC X.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT DYNF.
           MOVE "K009ONE" TO DY-REC.
           WRITE DY-REC
               INVALID KEY DISPLAY "K009 REFUSED " ST
               NOT INVALID KEY DISPLAY "K009 WRITTEN " ST
           END-WRITE.
           MOVE "K002TWO" TO DY-REC.
           WRITE DY-REC
               INVALID KEY DISPLAY "K002 REFUSED " ST
               NOT INVALID KEY DISPLAY "K002 WRITTEN " ST
           END-WRITE.
           CLOSE DYNF.
           OPEN EXTEND SEQF.
           DISPLAY "EXTEND " ST.
           MOVE "K009NEW" TO SQ-REC.
           WRITE SQ-REC
               INVALID KEY DISPLAY "K009 REFUSED " ST-1
               NOT INVALID KEY DISPLAY "K009 WRITTEN " ST-1
           END-WRITE.
           MOVE "K005NEW" TO SQ-REC.
           WRITE SQ-REC
               INVALID KEY DISPLAY "K005 REFUSED " ST
               NOT INVALID KEY DISPLAY "K005 WRITTEN " ST
           END-WRITE.
           MOVE "K010NEW" TO SQ-REC.
           WRITE SQ-REC
               INVALID KEY DISPLAY "K010 REFUSED " ST
               NOT INVALID KEY DISPLAY "K010 WRITTEN " ST
           END-WRITE.
           CLOSE SEQF.
           OPEN INPUT SEQF.
           PERFORM 4 TIMES
               READ SEQF
                   AT END DISPLAY "END"
                   NOT AT END DISPLAY SQ-REC
               END-READ
           END-PERFORM.
           CLOSE SEQF.
           STOP RUN.
