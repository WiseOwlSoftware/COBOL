      *>--- conformance-case
      *> id: e85-idx-keys-in-native-order
      *> rules: [1985-GR-IX.2.3.4-3, 1985-GR-IX.2.4.4-2,
      *>    1985-GR-IX.4.7.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.3.4 GR3: "For an indexed file, the collating
      *> sequence associated with the native character set is assumed.
      *> This is the sequence of values of a given key of reference
      *> used to process the file sequentially." The PROGRAM COLLATING
      *> SEQUENCE puts 3 before 2 before 1, as the relation condition
      *> shows, and does not apply to the keys: the records, written in
      *> the order 2, 3, 1, are read as 1, 2, 3 by the prime key, and
      *> by the alternate key, whose values descend where the prime key
      *> ascends, as 3, 2, 1. Under the program collating sequence both
      *> orders are reversed.
      *> §1985:IX.4.7.4 GR4: START compares "according to the collating
      *> sequence of the file". The first key greater than 1 is 2.
      *> Under the program collating sequence no key is greater than
      *> 1: the START gives the invalid key condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A35.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
               PROGRAM COLLATING SEQUENCE IS DESC-SEQ.
       SPECIAL-NAMES.
           ALPHABET DESC-SEQ IS "3" "2" "1".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85A35.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               ALTERNATE RECORD KEY IS XA.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 XK PIC X.
           05 XA PIC X.
       WORKING-STORAGE SECTION.
       01  W3 PIC X VALUE "3".
       PROCEDURE DIVISION.
       P1.
           IF W3 IS LESS THAN "1"
               DISPLAY "PROGRAM SEQUENCE 3 BEFORE 1"
           ELSE
               DISPLAY "PROGRAM SEQUENCE 1 BEFORE 3".
           OPEN OUTPUT X.
           MOVE "22" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W2 INVALID".
           MOVE "31" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W3 INVALID".
           MOVE "13" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W1 INVALID".
           CLOSE X.
           OPEN INPUT X.
           PERFORM R1 3 TIMES.
           MOVE "1" TO XA.
           START X KEY IS EQUAL TO XA
               INVALID KEY DISPLAY "START INVALID".
           PERFORM R2 3 TIMES.
           MOVE "1" TO XK.
           START X KEY IS GREATER THAN XK
               INVALID KEY DISPLAY "START 2 INVALID".
           READ X NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "AFTER 1 " XK.
           CLOSE X.
           STOP RUN.
       R1.
           READ X NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "PRIME " XK.
       R2.
           READ X NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "ALTERNATE " XA " OF " XK.
