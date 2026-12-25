      *>--- conformance-case
      *> id: pb5192-occurs-after-the-keys-1985
      *> rules: [1985-SR-VI.5.8.3-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5192-occurs-between-subject-and-key-1985
      *> and of pb5192-occurs-between-two-keys-1985: S stands behind
      *> both keys, so it is not between a key and the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5192AK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES ASCENDING KEY IS KA KB.
               10  KA PIC 9.
               10  KB PIC 9.
               10  S PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
