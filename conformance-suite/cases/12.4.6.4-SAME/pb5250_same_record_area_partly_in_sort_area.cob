      *>--- conformance-case
      *> id: pb5250_same_record_area_partly_in_sort_area
      *> rules: [SR-12.4.6.4.3-10, 2014-FMT-13.4.1,
      *>    2014-FMT-13.4.5.1, 2002-FMT-13.3.5.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB5250 - a SAME RECORD AREA clause (F1 F2) that shares F1 with a SAME SORT AREA clause (S1 F1) and
      *> omits F2 from it. §2023:12.4.6.4.3 SR10 asks only a FILE-AREA format SAME clause to lie inside the sort-merge-area
      *> clauses that name one of its files (§2002:12.3.6.2 SR10 the same). §1985:XI.2.5.3 SR5c says "that SAME clause",
      *> and the validated NIST program ST135A writes exactly this shape (SAME RECORD AREA FOR USELESS-FILE
      *> DEADWEIGHT-FILE beside SAME SORT SORTFILE-2E USELESS-FILE), so 1985 admits it too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5250Y.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "PB5250Y.TMP".
           SELECT F1 ASSIGN TO "PB5250Y1.DAT".
           SELECT F2 ASSIGN TO "PB5250Y2.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME SORT AREA FOR S1 F1.
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  RS1 PIC X(4).
       FD  F1.
       01  RF1 PIC X(4).
       FD  F2.
       01  RF2 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "PB5250Y OK".
           STOP RUN.
