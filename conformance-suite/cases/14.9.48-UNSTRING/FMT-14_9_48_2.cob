      *>--- conformance-case
      *> id: FMT-14_9_48_2
      *> rules: [FMT-14.9.48.2, GR-14.9.48.4-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.2 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last statement writes two OR phrases (three delimiters, each
      *> of which occurs) and NOT ON OVERFLOW as its only phrase of the
      *> pair. Fails if one OR phrase only, or NOT ON OVERFLOW only
      *> beside ON OVERFLOW, is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC     PIC X(5) VALUE "AB,CD".
       01 SRC3    PIC X(7) VALUE "A,B;C:D".
       01 T1      PIC X.
       01 T2      PIC X.
       01 T3      PIC X.
       01 T4      PIC X.
       01 F1      PIC X(2).
       01 F2      PIC X(2).
       01 PTR     PIC 99.
       01 TLY     PIC 99.
       01  PTR-E PIC Z9.
       01  TLY-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 1 TO PTR
           MOVE 0 TO TLY
           UNSTRING SRC DELIMITED BY ","
               INTO F1 F2
               WITH POINTER PTR
               TALLYING IN TLY
               ON OVERFLOW DISPLAY "OVF1"
               NOT ON OVERFLOW DISPLAY "NOOVF1"
           END-UNSTRING
           MOVE PTR TO PTR-E
           MOVE TLY TO TLY-E
           DISPLAY F1 "/" F2 "/" PTR-E "/" TLY-E
           MOVE 1 TO PTR
           MOVE 0 TO TLY
           MOVE SPACES TO F1
           UNSTRING SRC DELIMITED BY ","
               INTO F1
               WITH POINTER PTR
               TALLYING IN TLY
               ON OVERFLOW DISPLAY "OVF2"
               NOT ON OVERFLOW DISPLAY "NOOVF2"
           END-UNSTRING
           MOVE PTR TO PTR-E
           MOVE TLY TO TLY-E
           DISPLAY F1 "/" PTR-E "/" TLY-E
           UNSTRING SRC3 DELIMITED BY "," OR ";" OR ":"
               INTO T1 T2 T3 T4
               NOT ON OVERFLOW DISPLAY "NOOVF3"
           END-UNSTRING
           DISPLAY T1 "/" T2 "/" T3 "/" T4
           STOP RUN.
