      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-16
      *> rules: [2002-GR-14.8.44.3-16, 2014-GR-14.9.44.3-16]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.44.3 GR16 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(8) VALUE "AB,CD,EF".
       01 F1 PIC X(2) VALUE SPACES.
       01 F2 PIC X(2) VALUE SPACES.
       PROCEDURE DIVISION.
           UNSTRING SRC DELIMITED BY ","
               INTO F1 F2
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-UNSTRING
           DISPLAY "AFTER"
           DISPLAY F1
           DISPLAY F2
           UNSTRING SRC DELIMITED BY ","
               INTO F1 F2
               ON OVERFLOW GO TO OVERFLOW-P
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-UNSTRING
           DISPLAY "NO TRANSFER".
       OVERFLOW-P.
           DISPLAY "TRANSFERRED"
           STOP RUN.
