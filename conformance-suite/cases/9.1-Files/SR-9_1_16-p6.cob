      *>--- conformance-case
      *> id: SR-9_1_16-p6
      *> rules: [SR-9.1.16-p6]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-32, A.3-35, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.16 (Files). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the WEAK drafts (checked
      *> against the 2023 text, §2023:9.1.16) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Without an APPLY COMMIT clause CFILE is not
      *> subject to commit and rollback, so the rule is not exercised;
      *> add APPLY COMMIT ON CFILE (no LOCK clause, no UNLOCK).
      *> (§2023:9.1.16)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTLOCK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CFILE ASSIGN TO "CMTFILE2"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       I-O-CONTROL.
           APPLY COMMIT ON CFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  CFILE.
       01  CREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CFILE
           MOVE "ALPHA" TO CREC
           WRITE CREC
           COMMIT
           CLOSE CFILE
           OPEN I-O CFILE
           READ CFILE
           MOVE "GAMMA" TO CREC
           REWRITE CREC
           DISPLAY WS-STAT
           COMMIT
           CLOSE CFILE
           OPEN INPUT CFILE
           READ CFILE
           DISPLAY CREC
           CLOSE CFILE
           STOP RUN.
