      *>--- conformance-case
      *> id: data-description-entry-unnamed-and-two-keys-85
      *> rules: [1985-FMT-X.4.3.2, 1985-SR-X.4.3.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.5.4 GR1: "If this clause is omitted, the data item
      *> being described is treated as though FILLER had been
      *> specified."
      *> The format prints data-name-1 and FILLER in brackets, and KEY
      *> IS with data-name-3 followed by an ellipsis. The first record
      *> has neither name, its items are referenced by their own; the
      *> entry has no GLOBAL or EXTERNAL clause, which alone would ask
      *> for a data-name (§1985:X.4.3.3 SR5). The
      *> table has one KEY phrase with two data-names, ascending K1 and,
      *> within K1, K2.
      *> A SEARCH ALL finds the entry with K1 = 2 and K2 = 5, the
      *> fourth: its text is DD. A compiler that takes only the first
      *> key of the phrase refuses the second condition or finds another
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDUNNAMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01.
           05  UA PIC X(3) VALUE "ABC".
           05  UB PIC X(2) VALUE "XY".
       01  PIC X(4) VALUE "NONE".
       01  T-VALUES PIC X(20) VALUE "11AA13BB22CC25DD31EE".
       01  T-TABLE REDEFINES T-VALUES.
           05  TE OCCURS 5 TIMES
               ASCENDING KEY IS K1 K2
               INDEXED BY IX.
               10  K1 PIC 9.
               10  K2 PIC 9.
               10  TX PIC X(2).
       PROCEDURE DIVISION.
       M-P.
           DISPLAY UB UA.
           SEARCH ALL TE
               AT END DISPLAY "NOT FOUND"
               WHEN K1 (IX) = 2 AND K2 (IX) = 5
                   DISPLAY TX (IX).
           STOP RUN.
