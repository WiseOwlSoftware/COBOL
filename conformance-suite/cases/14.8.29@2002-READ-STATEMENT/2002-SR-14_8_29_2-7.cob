      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-7
      *> rules: [2002-SR-14.8.29.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.2 SR7: "If neither the NEXT phrase nor the
      *> PREVIOUS phrase is specified and ACCESS MODE SEQUENTIAL is
      *> specified in the file control entry for file-name-1, the
      *> NEXT phrase is implied." An indexed file and a relative file
      *> in sequential access: each READ F with no phrase takes the
      *> record after the last one, whatever the key item holds,
      *> until the at end condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "rdnexti.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-K.
           SELECT RL ASSIGN TO "rdnextr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IX-R.
          05 IX-K PIC X(2).
          05 IX-D PIC X(3).
       FD RL.
       01 RL-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IX RL
           MOVE "10" TO IX-K
           MOVE "TEN" TO IX-D
           WRITE IX-R
           MOVE "20" TO IX-K
           MOVE "TWY" TO IX-D
           WRITE IX-R
           MOVE "ONE" TO RL-R
           WRITE RL-R
           MOVE "TWO" TO RL-R
           WRITE RL-R
           CLOSE IX RL
           OPEN INPUT IX RL
           PERFORM 3 TIMES
               READ IX
                   AT END DISPLAY "INDEXED AT END"
                   NOT AT END DISPLAY "INDEXED " IX-D
               END-READ
               MOVE "10" TO IX-K
               READ RL
                   AT END DISPLAY "RELATIVE AT END"
                   NOT AT END DISPLAY "RELATIVE " RL-R
               END-READ
               MOVE 1 TO RK
           END-PERFORM
           CLOSE IX RL
           STOP RUN.
