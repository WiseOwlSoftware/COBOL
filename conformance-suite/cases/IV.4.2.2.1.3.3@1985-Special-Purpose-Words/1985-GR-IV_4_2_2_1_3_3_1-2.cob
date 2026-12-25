      *>--- conformance-case
      *> id: 1985-GR-IV_4_2_2_1_3_3_1-2
      *> rules: [1985-GR-IV.4.2.2.1.3.3.1-2, 1985-SR-IV.4.2.2.1.3.3.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.3.3.1 GR2; §1985:IV.4.2.2.1.3.3.1 p1 (Special
      *> Purpose Words). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-03.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-IV.4.2.2.1.3.3.1-p1 / -2: LINAGE-COUNTER is a
      * special register usable as an identifier of its category,
      * qualified by its file-name. After three lines it is 4 for RPT,
      * and there it is data-name-2 of a subscript: E (4) is D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09LINAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO P09RPT.
           SELECT RPT2 ASSIGN TO P09RPT2.
       DATA DIVISION.
       FILE SECTION.
       FD RPT LINAGE IS 10 LINES.
       01 RPT-REC PIC X(20).
       FD RPT2 LINAGE IS 5 LINES.
       01 RPT2-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       01 M PIC 99.
       01  N-E PIC Z9.
       01  M-E PIC Z9.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT RPT2.
           MOVE "LINE" TO RPT-REC.
           WRITE RPT-REC.
           WRITE RPT-REC.
           WRITE RPT-REC.
           MOVE "LINE" TO RPT-REC.
           WRITE RPT2-REC FROM RPT-REC.
           MOVE LINAGE-COUNTER OF RPT TO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           ADD LINAGE-COUNTER IN RPT2 LINAGE-COUNTER OF RPT GIVING M.
           MOVE M TO M-E
           DISPLAY "M=" M-E.
           IF LINAGE-COUNTER OF RPT2 = 1 DISPLAY "Q=T"
               ELSE DISPLAY "Q=F".
           DISPLAY "E=" E (LINAGE-COUNTER OF RPT).
           CLOSE RPT RPT2.
           STOP RUN.
