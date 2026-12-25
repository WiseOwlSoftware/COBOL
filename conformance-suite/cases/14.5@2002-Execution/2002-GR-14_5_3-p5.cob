      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p5
      *> rules: [2002-GR-14.5.3-p5, 2014-GR-14.6.3-p5, 2014-FMT-14.2.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.3 p5 (§2014:14.6.3): "If control is transferred
      *> either implicitly or explicitly to a paragraph containing no
      *> statements, execution proceeds as if the paragraph contained
      *> only a single sentence consisting of a CONTINUE statement."
      *> EMPTY-PARA is reached by a PERFORM and by a GO TO. EMPTY-2 is
      *> reached implicitly, after the last statement of NEXT-PARA, and
      *> control goes on to LAST-PARA. Fails if the run ends or repeats
      *> at an empty paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMPTYPAR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           PERFORM EMPTY-PARA.
           DISPLAY "AFTER PERFORM".
           GO TO EMPTY-PARA.
       EMPTY-PARA.
       NEXT-PARA.
           DISPLAY "FELL THROUGH".
       EMPTY-2.
       LAST-PARA.
           DISPLAY "FELL THROUGH AGAIN".
           STOP RUN.
