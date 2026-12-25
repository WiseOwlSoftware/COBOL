      *>--- conformance-case
      *> id: pb7032_relative_sequential_statements_85
      *> rules: [1985-SR-VIII.4.3.3-1, 1985-SR-VIII.4.4.3-1,
      *>    1985-GR-VIII.4.4.4-8, 1985-GR-VIII.4.4.4-16,
      *>    1985-SR-VIII.4.5.3-1, 1985-SR-VIII.4.6.3-1,
      *>    1985-SR-VIII.4.6.3-3, 1985-SR-VIII.4.9.3-1,
      *>    1985-SR-VIII.4.3.3-2, 1985-FMT-VIII.4.2.2,
      *>    1985-GR-VIII.1.3.4-L2.1]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-34, A.3-35, intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.4.3 SR1 (the EXTEND phrase only for a file in the
      *> sequential access mode) and the statements of a relative file
      *> in that mode. OPEN EXTEND puts the next record after the one of
      *> the highest number and moves its number to the relative key
      *> item (§1985:VIII.4.4.4 GR11, §1985:VIII.4.9.4 GR12), so the
      *> third record of a two-record file is number 3. In the
      *> sequential access mode REWRITE and DELETE name no INVALID KEY
      *> phrase (§1985:VIII.4.6.3 SR3, §1985:VIII.4.3.3 SR1), and
      *> act on the record the last READ made available
      *> (§1985:VIII.4.6.4 GR2, §1985:VIII.4.3.4 GR2): the record
      *> rewritten reads back changed and the record deleted is skipped
      *> by the next READ, which gives the record of number 3. READ INTO
      *> and WRITE FROM, the latter with an alphanumeric function as the
      *> source (§1985:VIII.4.9.3 SR1), use a storage area other than
      *> the record's. Each OPEN is successful and its status is
      *> 00 (§1985:VIII.4.4.4 GR16, §1985:VIII.1.3.4 GR1); for an
      *> OPTIONAL file that is not present, OPEN INPUT and OPEN I-O give
      *> 05, the I-O one creating the file (§1985:VIII.4.4.4 GR15,
      *> §1985:VIII.1.3.4 GR1), whose first READ is the at end
      *> condition, status 10 (§1985:VIII.1.3.4 GR2). Each leg fails
      *> if a record number, a status or a record is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032R03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "PB7032R3"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-SK
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL OPT-FILE ASSIGN TO "PB7032R3OPT"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS WS-OS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC          PIC X(6).
       FD  OPT-FILE.
       01  OPT-REC          PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-ST            PIC XX.
       01  WS-OS            PIC XX.
       01  WS-SK            PIC 9(3).
       01  WS-SHOW          PIC Z9.
       01  WS-IN            PIC X(6).
       01  WS-OUT           PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           DISPLAY "OPEN OUT " WS-ST.
           MOVE "AAAAAA" TO WS-IN.
           WRITE SEQ-REC FROM WS-IN
               INVALID KEY DISPLAY "W1 INVALID".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "W1 KEY" WS-SHOW.
           WRITE SEQ-REC FROM FUNCTION UPPER-CASE("bbbbbb")
               INVALID KEY DISPLAY "W2 INVALID".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "W2 KEY" WS-SHOW.
           CLOSE SEQ-FILE.
           OPEN EXTEND SEQ-FILE.
           DISPLAY "OPEN EXT " WS-ST.
           MOVE "CCCCCC" TO WS-IN.
           WRITE SEQ-REC FROM WS-IN
               INVALID KEY DISPLAY "W3 INVALID".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "W3 KEY" WS-SHOW.
           CLOSE SEQ-FILE.
           OPEN I-O SEQ-FILE.
           DISPLAY "OPEN IO " WS-ST.
           READ SEQ-FILE RECORD INTO WS-OUT
               AT END DISPLAY "EARLY END".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "R1 KEY" WS-SHOW " " WS-OUT.
           MOVE "A1A1A1" TO WS-IN.
           REWRITE SEQ-REC FROM WS-IN.
           DISPLAY "REWRITE " WS-ST.
           READ SEQ-FILE NEXT RECORD INTO WS-OUT
               AT END DISPLAY "EARLY END".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "R2 KEY" WS-SHOW " " WS-OUT.
           DELETE SEQ-FILE RECORD.
           DISPLAY "DELETE " WS-ST.
           READ SEQ-FILE INTO WS-OUT
               AT END DISPLAY "EARLY END".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "R3 KEY" WS-SHOW " " WS-OUT.
           READ SEQ-FILE
               AT END DISPLAY "END " WS-ST.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           DISPLAY "OPEN IN " WS-ST.
           READ SEQ-FILE INTO WS-OUT
               AT END DISPLAY "EARLY END".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "I1 KEY" WS-SHOW " " WS-OUT.
           READ SEQ-FILE INTO WS-OUT
               AT END DISPLAY "EARLY END".
           MOVE WS-SK TO WS-SHOW.
           DISPLAY "I2 KEY" WS-SHOW " " WS-OUT.
           READ SEQ-FILE
               AT END DISPLAY "I END " WS-ST.
           CLOSE SEQ-FILE.
           OPEN INPUT OPT-FILE.
           DISPLAY "OPT IN " WS-OS.
           READ OPT-FILE
               AT END DISPLAY "OPT END " WS-OS.
           CLOSE OPT-FILE.
           OPEN I-O OPT-FILE.
           DISPLAY "OPT IO " WS-OS.
           CLOSE OPT-FILE.
           OPEN INPUT OPT-FILE.
           DISPLAY "OPT AGAIN " WS-OS.
           READ OPT-FILE
               AT END DISPLAY "OPT END2 " WS-OS.
           CLOSE OPT-FILE LOCK.
           STOP RUN.
