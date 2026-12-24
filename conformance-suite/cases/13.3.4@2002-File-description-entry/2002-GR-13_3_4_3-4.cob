      *>--- conformance-case
      *> id: 2002-GR-13_3_4_3-4
      *> rules: [2002-GR-13.3.4.3-4]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.3.4.3 GR4 (File description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: The report writer logical record structure of
      *> the file associated with file-name-1 is defined by the
      *> implementor; what the text leaves to the implementor, which
      *> this test does not show: 'is defined by the implementor' leaves
      *> the layout of the report file's logical records open (length,
      *> control bytes, line-spacing representation), so only acceptance
      *> of a report FD and normal completion is portable (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-126); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWFDOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-A.
       REPORT SECTION.
       RD  RPT-A.
       01  DTL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A
           GENERATE DTL-LINE
           TERMINATE RPT-A
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
