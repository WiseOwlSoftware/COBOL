      *>--- conformance-case
      *> id: open-i-o-resets-key-of-reference-85
      *> rules: [1985-GR-IX.4.4.4-10]
      *> accept: [85]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR10: "When files are opened with the INPUT or
      *> I-O phrase, the file position indicator is set to the
      *> characters that have the lowest ordinal position in the
      *> collating sequence associated with the file, and the prime
      *> record key is established as the key of reference."
      *> The records are K003 (alternate key C), K005 (A), K007 (B).
      *> START on the alternate key = B makes that key the key of
      *> reference (§1985:IX.4.7.4 GR10), and READ NEXT gives K007.
      *> After CLOSE and OPEN I-O two READ NEXT statements give K003
      *> and K005, the order of the prime key.
      *> Fails if OPEN I-O leaves the alternate key as the key of
      *> reference: K005 and K007.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNIOKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "opniokey.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               ALTERNATE RECORD KEY IS X-ALT
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD  FX.
       01  X-REC.
           05  X-KEY PIC X(4).
           05  X-ALT PIC X.
       WORKING-STORAGE SECTION.
       01  ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FX.
           MOVE "K003C" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "INVALID KEY".
           MOVE "K005A" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "INVALID KEY".
           MOVE "K007B" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "INVALID KEY".
           CLOSE FX.
           OPEN INPUT FX.
           MOVE "B" TO X-ALT.
           START FX KEY IS EQUAL TO X-ALT
               INVALID KEY DISPLAY "INVALID KEY".
           READ FX NEXT RECORD AT END DISPLAY "AT END".
           DISPLAY "BY THE ALTERNATE KEY " X-KEY.
           CLOSE FX.
           OPEN I-O FX.
           READ FX NEXT RECORD AT END DISPLAY "AT END".
           DISPLAY "AFTER OPEN I-O " X-KEY.
           READ FX NEXT RECORD AT END DISPLAY "AT END".
           DISPLAY "AFTER OPEN I-O " X-KEY.
           CLOSE FX.
           STOP RUN.
