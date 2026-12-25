      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-25
      *> rules: [2002-SR-14.8.35.2-25, 2002-FMT-14.8.35.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR25: "Locale-name-1 shall be specified in
      *> the LOCALE clause of the SPECIAL-NAMES paragraph."
      *> MY-LOC is specified there, so the SET statement that names it
      *> is accepted, in the program and in the program contained in
      *> it, to which the paragraph applies (§2002:12.2.6.3 GR1). The
      *> date is then the one MY-LOC gives as an argument. A program
      *> refused fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-MY-LOC PIC X(40) GLOBAL.
       01  D-NOW    PIC X(40) GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE ("20021231" MY-LOC) TO D-MY-LOC
           SET LOCALE LC_ALL TO MY-LOC
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-NOW
           IF D-NOW = D-MY-LOC DISPLAY "SET"
           ELSE DISPLAY "NOT SET" END-IF
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT
           CALL "SETLOCI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOCI.
       PROCEDURE DIVISION.
       INNER-PARA.
           SET LOCALE LC_TIME TO MY-LOC
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-NOW
           IF D-NOW = D-MY-LOC DISPLAY "SET IN THE CONTAINED PROGRAM"
           ELSE DISPLAY "NOT SET IN THE CONTAINED PROGRAM" END-IF.
       END PROGRAM SETLOCI.
       END PROGRAM SETLOC.
