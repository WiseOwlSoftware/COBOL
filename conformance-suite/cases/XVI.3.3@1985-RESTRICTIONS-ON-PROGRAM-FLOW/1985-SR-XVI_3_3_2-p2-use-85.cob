      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_2-p2-use-85
      *> rules: [1985-SR-XVI.3.3.2-p2, 1985-GR-VI.6.21.4-16]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR26: "Any applicable USE AFTER EXCEPTION
      *> procedure is executed"
      *> Sections of one priority number are performed in the fixed
      *> and independent segments; the declarative is executed for
      *> the failed OPEN of the absent file made from the last of
      *> them, and ends the run.
      *> Sibling of the withdrawn 1985-SR-XVI_3_3_2-p2 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P12U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOFILE ASSIGN TO "S19NOFILE"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NOFILE.
       01  NOREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NOFILE.
       ERR-1.
           DISPLAY "USE".
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-1.
           GO TO S60A-1.
       S20 SECTION 20.
       S20-1.
           DISPLAY "S20".
       S30 SECTION 30.
       S30-1.
           DISPLAY "S30".
       S60A SECTION 60.
       S60A-1.
           PERFORM S20 THRU S30.
           PERFORM S60B.
           DISPLAY "DONE".
           STOP RUN.
       S60B SECTION 60.
       S60B-1.
           DISPLAY "S60B".
           OPEN INPUT NOFILE.
           DISPLAY "UNREACHED".
