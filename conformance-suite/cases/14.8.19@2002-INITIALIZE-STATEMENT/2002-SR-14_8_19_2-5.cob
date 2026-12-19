      *>--- conformance-case
      *> id: 2002-SR-14_8_19_2-5
      *> rules: [2002-SR-14.8.19.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.2 SR5 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WREC.
          05 WA PIC X(3) VALUE "ZZZ".
          05 WN PIC 9(3) VALUE 999.
       01  WN-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE WREC REPLACING ALPHANUMERIC DATA BY "ABC"
                                     NUMERIC DATA BY 7.
           DISPLAY WA.
           MOVE WN TO WN-E
           DISPLAY WN-E.
           DISPLAY WREC.
           STOP RUN.
