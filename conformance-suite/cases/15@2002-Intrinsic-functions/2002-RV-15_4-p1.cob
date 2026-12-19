      *>--- conformance-case
      *> id: 2002-RV-15_4-p1
      *> rules: [2002-RV-15.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.4 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9.
       01 D2 PIC 9.
       01 D3 PIC 9(8).
       01 D4 PIC 9(8).
       01  D1-E PIC X.
       01  D2-E PIC X.
       01  D3-E PIC ZZZZZZZ9.
       01  D4-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE D1 = FUNCTION INTEGER-OF-DATE (20000301)
                      - FUNCTION INTEGER-OF-DATE (20000228)
           COMPUTE D2 = FUNCTION INTEGER-OF-DATE (19000301)
                      - FUNCTION INTEGER-OF-DATE (19000228)
           COMPUTE D3 = FUNCTION DATE-OF-INTEGER
                    (FUNCTION INTEGER-OF-DATE (20040228) + 1)
           COMPUTE D4 = FUNCTION DATE-OF-INTEGER
                    (FUNCTION INTEGER-OF-DATE (21000228) + 1)
           MOVE D1 TO D1-E
           DISPLAY D1-E
           MOVE D2 TO D2-E
           DISPLAY D2-E
           MOVE D3 TO D3-E
           DISPLAY D3-E
           MOVE D4 TO D4-E
           DISPLAY D4-E
           STOP RUN.
