      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-3-occ-sr3-subject-first
      *> rules: [2014-SR-13.18.38.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR3: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSR3SUBJECTFIRST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY T K INDEXED BY IX.
             10 K PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
