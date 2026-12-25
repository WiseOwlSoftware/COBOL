      *>--- conformance-case
      *> id: cd-initial-clause-in-each-program
      *> rules: [2002-SR-A.1.2.2-2, 1985-SR-XIV.2.2.3-2,
      *>    2002-GR-8.6.2-p5]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR2: "Within a single program, the INITIAL
      *> clause may be specified in only one CD entry." Each of these
      *> three programs has one: CDIEACH, CDIEIN, which it contains,
      *> and CDIESEP, which is separate. A compiler that counts the
      *> clauses of the whole source, or of a program with those of the
      *> programs it contains, refuses the source.
      *> §2002:8.6.2: "Records, subordinate data items, and various
      *> associated control information described in the local-storage,
      *> linkage, communication, report, and screen sections are always
      *> internal." CDIEACH and CDIESEP give the CD, its record and its
      *> items the same names; each has its own storage, so CX holds
      *> FIRST after the call of CDIESEP, which stores THIRD in its CX.
      *> One storage for both shows THIRD twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIEACH.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CQ FOR INITIAL INPUT.
       01  CR.
           05 CX PIC X(12).
           05 CY PIC X(75).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "FIRST" TO CX.
           CALL "CDIEIN".
           CALL "CDIESEP".
           DISPLAY "CDIEACH " CX.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIEIN.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CT FOR INITIAL I-O
           SYMBOLIC TERMINAL IS TM.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "SECOND" TO TM.
           DISPLAY "CDIEIN " TM.
           EXIT PROGRAM.
       END PROGRAM CDIEIN.
       END PROGRAM CDIEACH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIESEP.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CQ FOR INITIAL INPUT.
       01  CR.
           05 CX PIC X(12).
           05 CY PIC X(75).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "THIRD" TO CX.
           DISPLAY "CDIESEP " CX.
           EXIT PROGRAM.
       END PROGRAM CDIESEP.
