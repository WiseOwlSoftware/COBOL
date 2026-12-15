      *>--- conformance-case
      *> id: pb7029-redefines-nested-condition-name-85
      *> rules: [1985-GR-VI.5.10.4-1, 1985-GR-VI.5.10.4-2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.4 GR1, "Storage allocation starts at data-name-2 and continues over a storage area
      *> sufficient to contain the number of character positions in the data item referenced by the
      *> data-name-1 or FILLER clause", and GR2, "When the same character position is defined by more
      *> than one data description entry, the data-name associated with any of those data description
      *> entries can be used to reference that character position." §1985:VI.5.10.3 SR12, "In level 2,
      *> data-name-2 may be subordinate to an entry which contains a REDEFINES clause", and SR8,
      *> multiple redefinitions of the same positions all name the original entry.
      *> RD-B redefines RD-A and its entry RD-B3 redefines RD-B1, a subordinate of
      *> the redefining entry: RD-A is "ABCD", RD-B3 (one character over RD-B1) reads "A", and moving
      *> "Z" to it gives RD-A1 "ZB". FLD (PIC 9, value 6) has the condition-name FLD-SIX and is
      *> redefined by FLD-R (PIC X) after it: FLD-SIX is true, and after MOVE "7" TO FLD-R it is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFNEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RD-A.
           02  RD-A1 PIC X(2) VALUE "AB".
           02  RD-A2 PIC X(2) VALUE "CD".
       01  RD-B REDEFINES RD-A.
           02  RD-B1 PIC X(2).
           02  RD-B3 REDEFINES RD-B1 PIC X.
           02  RD-B2 PIC X(2).
       01  FLD-REC.
           05  FLD PIC 9 VALUE 6.
               88  FLD-SIX VALUE 6.
           05  FLD-R REDEFINES FLD PIC X.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RD-A=" RD-A.
           DISPLAY "RD-B3=" RD-B3.
           MOVE "Z" TO RD-B3.
           DISPLAY "RD-A1=" RD-A1.
           IF FLD-SIX
               DISPLAY "FLD-SIX TRUE"
           ELSE
               DISPLAY "FLD-SIX FALSE"
           END-IF.
           MOVE "7" TO FLD-R.
           IF FLD-SIX
               DISPLAY "FLD-SIX TRUE"
           ELSE
               DISPLAY "FLD-SIX FALSE"
           END-IF.
           STOP RUN.
