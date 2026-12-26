      *>--- conformance-case
      *> id: table85-value-beside-occurs-under-redefines
      *> rules: [1985-SR-II.4.2-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: table85-initial-values-ok
      *> source-format: fixed
      *>---
      *> §1985:II.4.2: "The subordinate entries, following the
      *> REDEFINES entry, which are repeated due to OCCURS clauses,
      *> must not contain VALUE clauses." The marked entry has both
      *> clauses itself; in table85-value-under-redefines the OCCURS
      *> clause is in the entry above.
      *> Fails if a compiler looks for the OCCURS clause only in the
      *> entries above the VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85TV05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SERIES.
           02  FILLER PIC X(3) VALUE "abc".
           02  FILLER PIC X(3) VALUE "def".
           02  FILLER PIC X(3) VALUE "ghi".
       01  WS-SHOWN REDEFINES WS-SERIES.
<<         02  WS-ROW PIC X(3) OCCURS 3 VALUE "zzz".
       01  WS-WHOLE VALUE "stuvwx".
           02  WS-PART PIC X(3) OCCURS 2.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "SERIES " WS-ROW (1) " " WS-ROW (2) " " WS-ROW (3).
           DISPLAY "WHOLE  " WS-PART (1) " " WS-PART (2).
           STOP RUN.
