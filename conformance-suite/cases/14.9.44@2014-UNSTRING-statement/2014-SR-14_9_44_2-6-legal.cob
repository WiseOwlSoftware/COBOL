      *>--- conformance-case
      *> id: 2014-SR-14_9_44_2-6-legal
      *> rules: [2014-SR-14.9.44.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.2 SR6 (UNSTRING statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r42 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.44.2 SR6. The control: identifier-7 is an
      *> elementary numeric integer item of sufficient size. The
      *> examination starts at position 4, so R gets CD5 and the
      *> pointer is 7, one more than the size of S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "AB,CD5".
       01 R PIC X(6).
       01 P PIC 99 VALUE 4.
       01 P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING S INTO R WITH POINTER P
           MOVE P TO P-E
           DISPLAY "[" R "] " P-E
           STOP RUN.
