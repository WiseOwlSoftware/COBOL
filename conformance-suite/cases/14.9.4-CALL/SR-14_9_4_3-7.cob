      *>--- conformance-case
      *> id: SR-14_9_4_3-7
      *> rules: [SR-14.9.4.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR7 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.4.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LS-A-E PIC ZZZ9.
       01  LS-B-E PIC ZZZ9.
       01  LS-R-E PIC ZZZ9.
       LOCAL-STORAGE SECTION.
       01 LS-A PIC 9(4) VALUE 10.
       01 LS-B PIC 9(4) VALUE 20.
       01 LS-R PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE LS-A
                                BY CONTENT LS-B
                          RETURNING LS-R
           MOVE LS-A TO LS-A-E
           DISPLAY LS-A-E
           MOVE LS-B TO LS-B-E
           DISPLAY LS-B-E
           MOVE LS-R TO LS-R-E
           DISPLAY LS-R-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B RETURNING L-R.
           ADD L-B TO L-A
           MOVE 99 TO L-B
           COMPUTE L-R = L-A + 5
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
