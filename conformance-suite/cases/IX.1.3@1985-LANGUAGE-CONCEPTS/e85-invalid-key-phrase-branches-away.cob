      *>--- conformance-case
      *> id: e85-invalid-key-phrase-branches-away
      *> rules: [1985-GR-IX.1.3.5-2, 1985-GR-VIII.1.3.5-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.1.3.5 rule 2 and §1985:VIII.1.3.5 rule 2, on the
      *> INVALID KEY phrase: "If a procedure branching or conditional
      *> statement which causes explicit transfer of control is executed,
      *> control is transferred in accordance with the rules for that
      *> statement".
      *> The second WRITE of each file repeats a key, so the invalid key
      *> condition exists, and its INVALID KEY phrase holds GO TO.
      *> Control goes to the named paragraph; neither the statement after
      *> the WRITE nor the paragraph between is executed. X is an indexed
      *> file, L a relative one. A compiler that returns to the end of
      *> the WRITE shows a line with FELL THROUGH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DIKB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "S7DIKBX.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X-K.
           SELECT L ASSIGN TO "S7DIKBL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS L-K.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-V PIC X(2).
       FD  L.
       01  L-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  L-K PIC 9(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X L.
           MOVE "K1V1" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "X FIRST INVALID".
           MOVE "K1V2" TO X-R.
           WRITE X-R
               INVALID KEY GO TO P2
               NOT INVALID KEY DISPLAY "X SECOND WRITTEN".
           DISPLAY "X FELL THROUGH".
       P1-B.
           DISPLAY "P1-B REACHED".
       P2.
           DISPLAY "P2 AFTER THE INDEXED FILE".
           MOVE 7 TO L-K.
           MOVE "L7V1" TO L-R.
           WRITE L-R INVALID KEY DISPLAY "L FIRST INVALID".
           MOVE "L7V2" TO L-R.
           WRITE L-R
               INVALID KEY GO TO P3
               NOT INVALID KEY DISPLAY "L SECOND WRITTEN".
           DISPLAY "L FELL THROUGH".
       P2-B.
           DISPLAY "P2-B REACHED".
       P3.
           DISPLAY "P3 AFTER THE RELATIVE FILE".
           CLOSE X L.
           STOP RUN.
