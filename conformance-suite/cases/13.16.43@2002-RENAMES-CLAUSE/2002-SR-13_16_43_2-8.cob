      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-8
      *> rules: [2002-SR-13.16.43.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR8 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FA          PIC X(2) VALUE "AB".
           05  FB          PIC X(2) VALUE "CD".
           05  FC          PIC X(2) VALUE "EF".
       66  R-THRU    RENAMES FA THRU FB.
       66  R-THROUGH RENAMES FA THROUGH FB.
       66  R-TAIL    RENAMES FB THROUGH FC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY R-THRU
           DISPLAY R-THROUGH
           DISPLAY R-TAIL
           IF R-THRU = R-THROUGH
               DISPLAY "EQUIVALENT"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
