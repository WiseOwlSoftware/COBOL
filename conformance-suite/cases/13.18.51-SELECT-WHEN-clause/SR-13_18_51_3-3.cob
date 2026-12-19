      *>--- conformance-case
      *> id: SR-13_18_51_3-3
      *> rules: [SR-13.18.51.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.51.3 SR3 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC-A SELECT WHEN TYPE-A.
           05 REC-TYPE PIC X.
              88 TYPE-A VALUE "A".
              88 TYPE-B VALUE "B".
           05 A-DATA PIC X(9).
       01  TREC-B SELECT WHEN TYPE-B.
           05 FILLER PIC X.
           05 B-NUM PIC 9(4).
           05 FILLER PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  B-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "AALPHABETS" TO TREC-A
           WRITE TREC-A
           MOVE "B1234" TO TREC-B
           WRITE TREC-B
           CLOSE TFILE
           OPEN INPUT TFILE
           PERFORM UNTIL WS-EOF = "Y"
              READ TFILE
                 AT END
                    MOVE "Y" TO WS-EOF
                 NOT AT END
                    IF TYPE-A
                       DISPLAY "TYPE A " A-DATA
                    END-IF
                    IF TYPE-B
                       MOVE B-NUM TO B-NUM-E
                       DISPLAY "TYPE B " B-NUM-E
                    END-IF
              END-READ
           END-PERFORM
           CLOSE TFILE
           STOP RUN.
