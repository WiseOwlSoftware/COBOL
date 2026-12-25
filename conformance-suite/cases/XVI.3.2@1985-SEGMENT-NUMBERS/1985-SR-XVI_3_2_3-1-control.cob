      *>--- conformance-case
      *> id: 1985-SR-XVI_3_2_3-1-control
      *> rules: [1985-SR-XVI.3.2.3-1, 1985-SR-XVI.3.2.3-3]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XVI_3_2_3-1, 1985-SR-XVI_3_2_3-3 and
      *> suite85-section-number-not-an-integer. §1985:XVI.3.2.3 SR1:
      *> "The segment-number must be an integer ranging in value from 0
      *> through 99." §1985:XVI.3.2.3 SR3: "Sections in the declaratives
      *> must contain segment-numbers less than 50." The declarative
      *> section has the segment-number 49, the largest it may have, and
      *> the last section 99, the end of the range. No file is opened,
      *> so the declarative procedure is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGNUMC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DEC-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DEC-1.
           DISPLAY "DECLARATIVE NOT TAKEN".
       END DECLARATIVES.
       MAIN-SEC SECTION 0.
       M-1.
           DISPLAY "FIRST SECTION".
           GO TO L-1.
       LAST-SEC SECTION 99.
       L-1.
           DISPLAY "LAST SECTION".
           STOP RUN.
