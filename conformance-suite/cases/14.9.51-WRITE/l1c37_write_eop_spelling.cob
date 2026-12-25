      *>--- conformance-case
      *> id: l1c37_write_eop_spelling
      *> rules: [SR-14.9.51.3-20, 1985-SR-VII.4.7.3-9,
      *>    2014-FMT-14.9.47.1, 2014-SR-14.9.47.2-19,
      *>    2014-GR-14.9.47.3-25, 1985-FMT-VII.4.7.2,
      *>    1985-GR-VII.4.7.4-11, FMT-14.9.51.2, 2002-SR-14.8.47.2-19,
      *>    2002-GR-14.8.47.3-24]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.51.3 SR20 — EOP and END-OF-PAGE are equivalent
      *> Rule: "The words END-OF-PAGE and EOP are equivalent."
      *>   cite.py --check 14.9.51.3 "The words END-OF-PAGE and EOP
      *>   are equivalent" -> OK  §2023:14.9.51.3 SR20  (Syntax rules)
      *> Supporting rules (cite.py mislabels list items, PB1554; the
      *> numbers below were re-read from specs/ISO_COBOL_2023.md):
      *>   cite.py --check 14.9.51.4 "If the END-OF-PAGE phrase is
      *>   specified, control is transferred to imperative-statement-1"
      *>   -> OK  §2023:14.9.51.4 GR27b
      *>   cite.py --check 14.9.51.4 "control is transferred to
      *>   imperative-statement-2 of the NOT END-OF-PAGE phrase"
      *>   -> OK  §2023:14.9.51.4 GR28
      *>   cite.py --check 14.9.51.4 "This occurs when the associated
      *>   LINAGE-COUNTER is equal to or exceeds the current value of
      *>   the footing start and is less than the page size"
      *>   -> OK  §2023:14.9.51.4 GR26b
      *>   cite.py --check 13.18.34.4 "The value of LINAGE-COUNTER is
      *>   automatically set to one at the time an OPEN statement with
      *>   the OUTPUT phrase is executed for the associated file"
      *>   -> OK  §2023:13.18.34.4 GR7d  (cite.py prints "7) a)")
      *>   cite.py --check 13.18.34.4 "When the ADVANCING phrase of the
      *>   WRITE statement is not specified, the LINAGE-COUNTER is
      *>   incremented by the value one"
      *>   -> OK  §2023:13.18.34.4 GR7c.3  (cite.py prints "7) a)")
      *> DERIVATION. LINAGE 5 WITH FOOTING AT 3: OPEN OUTPUT sets the
      *> counter to 1; each WRITE (no ADVANCING) adds one. The counter
      *> never reaches the page size 5, so only GR26 b) can raise EOP
      *> (no page-size boundary question arises).
      *>   W1 -> 2: 2 < footing 3, no EOP; NOT phrase (spelled EOP)
      *>         runs (GR28)                         -> "W1 NOT 2"
      *>   W2 -> 3: 3 >= 3 and < 5, EOP; AT phrase (spelled EOP) runs
      *>         (GR27 b))                           -> "W2 AT 3"
      *>   W3 -> 4: EOP; AT phrase (spelled EOP, NOT spelled EOP)
      *>                                             -> "W3 AT 4"
      *> LINAGE-COUNTER's size is implementor-defined, so it is MOVEd
      *> to a PIC 9 item before display.
      *> Each statement mixes the two spellings, so an implementation
      *> that did not treat EOP as END-OF-PAGE rejects the program or
      *> routes a phrase to the wrong branch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "L1C37A.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 5 LINES WITH FOOTING AT 3.
       01 PREC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LC PIC 9.
       01  LC-E PIC X.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT PRTF
           MOVE "LINE1" TO PREC
           WRITE PREC
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W1 AT " LC-E
               NOT AT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W1 NOT " LC-E
           END-WRITE
           MOVE "LINE2" TO PREC
           WRITE PREC
               AT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W2 AT " LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W2 NOT " LC-E
           END-WRITE
           MOVE "LINE3" TO PREC
           WRITE PREC
               AT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W3 AT " LC-E
               NOT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W3 NOT " LC-E
           END-WRITE
           CLOSE PRTF
           STOP RUN.
