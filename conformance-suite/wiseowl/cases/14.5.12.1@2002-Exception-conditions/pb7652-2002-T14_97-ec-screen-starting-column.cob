      *>--- conformance-case
      *> id: pb7652-2002-T14_97-ec-screen-starting-column
      *> rules: [2002-GR-14.5.12.1.5-T14.97]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 names EC-SCREEN-STARTING-COLUMN
      *> ("Screen item starting column exceeds line size"), an
      *> exception-name of the screen facility. §2002:B.3 item 1 makes
      *> the screen section and the screen formats of ACCEPT and DISPLAY
      *> processor-dependent, and §2002:3.1.5: "Language elements that
      *> pertain to specific processor-dependent elements for which
      *> support is not claimed need not be implemented". WiseOwl COBOL
      *> does not claim the screen facility at 2002 (conformance
      *> statement, section 5, row A.4.2), so the name, which pertains
      *> to it, is refused by name with COBOL1707, whose text states
      *> that decline in the 2002 terms (kb/Work PB7652).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB76526.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-STARTING-COLUMN.
       D-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           STOP RUN.
