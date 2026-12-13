      *>--- conformance-case
      *> id: pb7028_glossary_words_85
      *> rules: [1985-SR-III.2-p69, 1985-GR-III.2-p126,
      *>    1985-GR-III.2-p151]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: three glossary definitions in their legal use.
      *> §1985:III.2 p69 (cite.py: OK): "Data-Name. A user-defined word
      *> that names a data item described in a data description entry."
      *> §1985:III.2 p126 (cite.py: OK): "Implementor-Name. A
      *> system-name that refers to a particular feature available on
      *> that implementor's computing system." §1985:III.2 p151
      *> (cite.py: OK): "Key Word. A reserved word or function-name
      *> whose presence is required when the format in which the word
      *> appears is used in a source program."
      *> The program names a file's storage with the implementor-name
      *> WORKFILE in the ASSIGN clause (the system-name the format
      *> asks for), writes the record ABC through the data-name WF-R and
      *> reads it back into the data-name WS-IN. The key words of each
      *> statement (OPEN OUTPUT, WRITE, CLOSE, READ INTO, AT END,
      *> SEARCH ALL, WHEN) are all present. A data-name in the KEY
      *> phrase of OCCURS stands alone: KEYV is neither subscripted nor
      *> qualified there.
      *> Derivation: the record written is ABC and the DISPLAY of WS-IN
      *> shows ABC. The table's ascending keys are 1, 2, 3; SEARCH ALL
      *> finds KEYV = 2 at the second entry, whose label is TWO.
      *> How it can fail: a compiler that refuses the system-name in the
      *> ASSIGN clause, or the data-name in the KEY phrase, or that
      *> searches the wrong entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028GLW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO WORKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WF-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ENT OCCURS 3 TIMES ASCENDING KEY IS KEYV
                   INDEXED BY IX.
               10  KEYV PIC 9.
               10  LBL  PIC X(3).
       01  WS-IN PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WF.
           MOVE "ABC" TO WF-R.
           WRITE WF-R.
           CLOSE WF.
           OPEN INPUT WF.
           READ WF INTO WS-IN AT END DISPLAY "A NONE".
           CLOSE WF.
           DISPLAY "A " WS-IN.
           MOVE "1ONE" TO ENT (1).
           MOVE "2TWO" TO ENT (2).
           MOVE "3TRI" TO ENT (3).
           SEARCH ALL ENT
               AT END DISPLAY "B NONE"
               WHEN KEYV (IX) = 2 DISPLAY "B " LBL (IX).
           STOP RUN.
