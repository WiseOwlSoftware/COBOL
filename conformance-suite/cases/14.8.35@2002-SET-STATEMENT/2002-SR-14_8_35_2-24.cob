      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-24
      *> rules: [2002-SR-14.8.35.2-24, 2002-FMT-14.8.35.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR24: "If USER-DEFAULT is specified as the
      *> first operand, identifier-10 or locale-name-1 shall be
      *> specified in the TO phrase."
      *> Both are written: MY-LOC, a locale-name, and P, a pointer to
      *> the user default locale saved before it (§2002:14.8.35.3
      *> GR24). The two statements are accepted and take effect: with
      *> LC_TIME taken from the user default, the date is the one
      *> MY-LOC gives as an argument, and then the one written before
      *> the first SET. A program refused fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUDEF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P         USAGE POINTER.
       01  D-FIRST   PIC X(40).
       01  D-MY-LOC  PIC X(40).
       01  D-NOW     PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-FIRST
           MOVE FUNCTION LOCALE-DATE ("20021231" MY-LOC) TO D-MY-LOC
           SET P TO LOCALE USER-DEFAULT
           SET LOCALE USER-DEFAULT TO MY-LOC
           PERFORM GET-DATE
           IF D-NOW = D-MY-LOC DISPLAY "FROM THE LOCALE-NAME"
           ELSE DISPLAY "ANOTHER DATE" END-IF
           SET LOCALE USER-DEFAULT TO P
           PERFORM GET-DATE
           IF D-NOW = D-FIRST DISPLAY "FROM THE POINTER"
           ELSE DISPLAY "ANOTHER DATE" END-IF
           STOP RUN.
       GET-DATE.
           SET LOCALE LC_TIME TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D-NOW.
