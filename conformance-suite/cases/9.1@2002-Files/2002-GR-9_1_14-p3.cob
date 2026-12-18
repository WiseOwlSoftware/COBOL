      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p3
      *> rules: [2002-GR-9.1.14-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How do job control or other-language file sharing facilities
      *> interact with COBOL SHARING modes and record locks? The 2002
      *> text leaves this wholly to the implementor, so no observable
      *> outcome follows. Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHARE1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRTST"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "SHARED-REC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN SHARING WITH ALL OTHER INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY F1-REC
           DISPLAY WS-FS
           CLOSE F1
           STOP RUN.
