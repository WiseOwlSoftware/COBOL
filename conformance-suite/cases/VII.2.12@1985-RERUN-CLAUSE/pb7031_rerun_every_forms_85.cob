      *>--- conformance-case
      *> id: pb7031_rerun_every_forms_85
      *> rules: [1985-FMT-VII.2.12.2, 1985-SR-VII.2.12.3-1,
      *>     1985-SR-VII.2.12.3-2, 1985-SR-VII.2.12.3-3,
      *>     1985-SR-VII.2.12.3-4, 1985-FMT-VII.2.10.2]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.2 and §1985:VII.2.12.3 SR1 to SR4 (THE RERUN
      *> CLAUSE), the legal forms. The I-O-CONTROL paragraph below
      *> writes each form of the RERUN clause, with ON and without,
      *> with END OF and without, and each obeys its syntax rule:
      *>   SR1 file-name-1 (RR) is a sequentially organized file;
      *>   SR2 END OF REEL / END OF UNIT name file-name-2 sequential
      *>       (F1, F2 are ORGANIZATION IS SEQUENTIAL);
      *>   SR3 the RECORDS form names implementor-name-1
      *>       (SYSCKPT) in the ON phrase, and so does CLOCK-UNITS;
      *>   SR4 more than one RERUN clause for a file-name-2, each
      *>       integer-1 RECORDS phrase on a different file-name-2 (F1,
      *>       F2) and each END OF REEL or END OF UNIT phrase on a
      *>       different file-name-2 (F1, F3 REEL, F2, F4 UNIT);
      *>   SR5 one RERUN clause has the CLOCK-UNITS phrase;
      *>   GR2a the REEL form without ON names an output file (F3);
      *>   GR2f, g the condition-name is of a switch the SPECIAL-NAMES
      *>       paragraph defines (SW-ON), with an implementor-name and
      *>       with an output file (RR) in the ON phrase.
      *> §1985:VII.2.12.4 GR2 requires an implementor to provide at
      *> least one of the forms, so a conforming compiler may refuse the
      *> others; WiseOwl provides every form. A compiler that refuses
      *> one of these legal clauses stops before the program runs; the program then writes F1 and F2 and reads
      *> them back, so the run shows the clauses cost the files nothing.
      *> Expected: the two records each file holds, in write order:
      *> F1 holds ALPHA and BRAVO, F2 holds CHARL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH ON STATUS IS SW-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb7031a1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb7031a2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "pb7031a3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "pb7031a4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RR ASSIGN TO "pb7031arr.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           RERUN ON RR EVERY END OF REEL OF F1
           RERUN ON SYSCKPT EVERY 100 RECORDS OF F1
           RERUN ON SYSCKPT EVERY 50 RECORDS OF F2
           RERUN ON RR EVERY END OF UNIT OF F2
           RERUN EVERY REEL OF F3
           RERUN ON SYSCKPT EVERY UNIT F4
           RERUN ON SYSCKPT EVERY 9 CLOCK-UNITS
           RERUN ON SYSCKPT EVERY SW-ON
           RERUN ON RR EVERY SW-ON.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3.
       01  F3-REC PIC X(5).
       FD  F4.
       01  F4-REC PIC X(5).
       FD  RR.
       01  RR-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2 F3 F4 RR.
           MOVE "ALPHA" TO F1-REC.
           WRITE F1-REC.
           MOVE "BRAVO" TO F1-REC.
           WRITE F1-REC.
           MOVE "CHARL" TO F2-REC.
           WRITE F2-REC.
           CLOSE F1 F2 F3 F4 RR.
           OPEN INPUT F1 F2.
           READ F1 AT END DISPLAY "F1 EMPTY".
           DISPLAY "F1 " F1-REC.
           READ F1 AT END DISPLAY "F1 EMPTY".
           DISPLAY "F1 " F1-REC.
           READ F2 AT END DISPLAY "F2 EMPTY".
           DISPLAY "F2 " F2-REC.
           CLOSE F1 F2.
           STOP RUN.
