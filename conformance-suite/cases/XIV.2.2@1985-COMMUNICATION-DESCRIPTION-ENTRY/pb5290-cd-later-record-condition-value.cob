      *>--- conformance-case
      *> id: pb5290-cd-later-record-condition-value
      *> rules: [1985-SR-XIV.2.2.3-9, 2002-SR-A.1.2.2-9]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: pb5290-cd-later-record-condition-value-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.3 SR9 (§2002:A.1.2.2 SR9 the same) of the record
      *> description entries after an output CD entry: "Multiple
      *> redefinitions of this record are permitted; however, only the
      *> first redefinition may contain VALUE clauses." The marked
      *> condition-name entry of the second record has a VALUE clause; the
      *> control has the condition-name in the first record. Fails if
      *> condition-names are exempted, as they are of the rule of the
      *> REDEFINES clause (kb/Work PB5290).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5290N2.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CO FOR OUTPUT
           STATUS KEY IS CO-ST.
       01  R1.
           02 R1-A PIC X(8).
           02 R1-ST PIC XX.
           02 R1-B PIC X(13).
       01  R2.
           02 R2-A PIC X(8).
           02 R2-ST PIC XX.
<<            88 R2-OK VALUE "00".
           02 R2-B PIC X(13).
       PROCEDURE DIVISION.
       P1.
           MOVE "00" TO CO-ST.
           DISPLAY CO-ST.
           STOP RUN.
