      *>--- conformance-case
      *> id: 2002-FMT-13_16_18_1
      *> rules: [2002-FMT-13.16.18.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.18.1 (Entry-name clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GROUP.
           05 WS-A PIC X(3) VALUE "ABC".
           05 FILLER PIC X(1) VALUE "-".
           05 WS-B PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           DISPLAY WS-GROUP.
           DISPLAY WS-A.
           DISPLAY WS-B.
           STOP RUN.
