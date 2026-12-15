      *>--- conformance-case
      *> id: pb7031_rerun_clock_units_85
      *> rules: [1985-SR-VII.2.12.3-3, 1985-SR-VII.2.12.3-5]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it writes the CLOCK-UNITS form of the RERUN clause,
      *>   and "The implementor must provide at least one" of the forms of the
      *>   clause (§1985:VII.2.12.4 GR2), so a conforming compiler may refuse
      *>   this one.
      *> §1985:VII.2.12.3 SR3, SR5 (THE RERUN CLAUSE), the legal form
      *> of the CLOCK-UNITS phrase. SR3: when the integer-2 CLOCK-UNITS
      *> phrase is specified, implementor-name-1 is given in the RERUN
      *> clause (SYSCKPT). SR5: only one RERUN clause contains the
      *> CLOCK-UNITS phrase. §1985:VII.2.12.4 GR2 requires an
      *> implementor to provide at least one of the forms of the clause,
      *> so a conforming compiler may refuse this one; WiseOwl provides
      *> it. The file is written and read back, so the clause costs it
      *> nothing: its record is what was written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb7031t1.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           RERUN ON SYSCKPT EVERY 10 CLOCK-UNITS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "DELTA" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "F1 EMPTY".
           DISPLAY "F1 " F1-REC.
           CLOSE F1.
           STOP RUN.
