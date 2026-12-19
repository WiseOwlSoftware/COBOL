      *>--- conformance-case
      *> id: 2002-SR-13_14_2-5
      *> rules: [2002-SR-13.14.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR5 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTRDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC EXTERNAL.
           05  EXT-A PIC X(4).
           05  EXT-B REDEFINES EXT-A PIC 9(4).
       01  EXT-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1234" TO EXT-A
           MOVE EXT-B TO EXT-B-E
           DISPLAY EXT-B-E
           ADD 1 TO EXT-B
           DISPLAY EXT-A
           STOP RUN.
