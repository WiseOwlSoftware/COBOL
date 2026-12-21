      *>--- conformance-case
      *> id: SR-14_9_4_3-16
      *> rules: [SR-14.9.4.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR16 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.4.3 SR16) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROTO AS "SUBP" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LX.
       END PROGRAM SUBPROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROTO AS "SUBP".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC 9(4) VALUE 5.
       01  WX-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL SUBPROTO USING BY REFERENCE WX
           MOVE WX TO WX-E
           DISPLAY "MAIN " WX-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LX-E PIC ZZZ9.
       LINKAGE SECTION.
       01 LX PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LX.
           MOVE LX TO LX-E
           DISPLAY "SUBP " LX-E
           ADD 10 TO LX
           GOBACK.
       END PROGRAM SUBP.
