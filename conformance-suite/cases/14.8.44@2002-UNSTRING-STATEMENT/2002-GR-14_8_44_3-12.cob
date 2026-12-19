      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-12
      *> rules: [2002-GR-14.8.44.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR12 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC     PIC X(8) VALUE "AB,CD,EF".
       01  F1      PIC XX VALUE SPACES.
       01  F2      PIC XX VALUE SPACES.
       01  PTR     PIC 99 VALUE 4.
       01  TLY     PIC 99 VALUE 10.
       01  TLY-E PIC Z9.
       01  PTR-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY ","
               INTO F1 F2
               WITH POINTER PTR
               TALLYING IN TLY
           END-UNSTRING
           DISPLAY F1
           DISPLAY F2
           MOVE TLY TO TLY-E
           DISPLAY TLY-E
           MOVE PTR TO PTR-E
           DISPLAY PTR-E
           STOP RUN.
