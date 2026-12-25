      *>--- conformance-case
      *> id: indexed-write-keeps-the-file-position-85
      *> rules: [1985-GR-IX.4.9.4-5]
      *> accept: [85]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.4 GR5: "The file position indicator is not
      *> affected by the execution of a WRITE statement."
      *> §1985:IX.4.5.4 GR4d: after a READ, the next record is "first
      *> existing record in the file whose key value is greater than
      *> the file position indicator". The random READ of K01 sets the
      *> indicator to K01. The WRITE of K10 leaves it there, so READ
      *> NEXT gives K02, K03, the new K10, and then the at end
      *> condition. If the WRITE moved the indicator to K10, the first
      *> READ NEXT would be at end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXWRFPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IXWRFPI.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY PIC X(3).
           05  IX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  IX-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "K01ONE" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "K02TWO" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "K03TRI" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE IXF.
           OPEN I-O IXF.
           MOVE "K01" TO IX-KEY.
           READ IXF INVALID KEY DISPLAY "BAD READ".
           DISPLAY "READ " IX-REC.
           MOVE "K10TEN" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           DISPLAY "WRITE " IX-ST.
           PERFORM 4 TIMES
               READ IXF NEXT RECORD
                   AT END DISPLAY "AT END " IX-ST
                   NOT AT END DISPLAY "NEXT " IX-REC
               END-READ
           END-PERFORM.
           CLOSE IXF.
           STOP RUN.
