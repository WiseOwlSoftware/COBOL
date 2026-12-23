      *>--- conformance-case
      *> id: GR-14_9_48_4-5
      *> rules: [GR-14.9.48.4-5, 2014-GR-14.9.44.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR5 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(11) VALUE "ABC,DEF,GHI".
       01 A   PIC X(3).
       01 P   PIC 99 VALUE 5.
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING SRC DELIMITED BY ","
               INTO A
               WITH POINTER P
           END-UNSTRING
           DISPLAY A
           MOVE P TO P-E
           DISPLAY P-E
           STOP RUN.
