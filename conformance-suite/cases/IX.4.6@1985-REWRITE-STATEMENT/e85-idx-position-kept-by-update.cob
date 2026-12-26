      *>--- conformance-case
      *> id: e85-idx-position-kept-by-update
      *> rules: [1985-GR-IX.4.6.4-7, 1985-GR-IX.1.3.3-p1,
      *>    1985-GR-IX.1.3.1-p2, 1985-GR-IX.4.5.4-4]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.4 GR7: "The file position indicator is not
      *> affected by the execution of a REWRITE statement."
      *> §1985:IX.1.3.3 p1: it "is affected only by the CLOSE, OPEN,
      *> READ, and START statements". Records 1, 3, 5 and 7 in dynamic
      *> access: after READ NEXT gives 1, a REWRITE of 5 leaves 3 as
      *> the next record; a DELETE of 7 and a WRITE of 4 leave the
      *> record after 3 as the next one, now 4. A REWRITE, WRITE or
      *> DELETE that moves the indicator to its own record gives 7
      *> after the first or 5 or the end after the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85A15.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-K.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 X-K PIC X.
           05 X-V PIC X(3).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X.
           MOVE "1ONE" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W1 INVALID".
           MOVE "3THR" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W3 INVALID".
           MOVE "5FIV" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W5 INVALID".
           MOVE "7SEV" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W7 INVALID".
           CLOSE X.
           OPEN I-O X.
           PERFORM R1.
           MOVE "5NEW" TO X-R.
           REWRITE X-R INVALID KEY DISPLAY "RW INVALID".
           PERFORM R1.
           MOVE "7" TO X-K.
           DELETE X RECORD INVALID KEY DISPLAY "DEL INVALID".
           MOVE "4FOU" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W4 INVALID".
           PERFORM R1.
           PERFORM R1.
           READ X NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " X-R.
           CLOSE X.
           STOP RUN.
       R1.
           READ X NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "NEXT " X-R.
