      *>--- conformance-case
      *> id: g2002-call-on-overflow-numeric-target
      *> rules: [2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2002-call-on-overflow-numeric-target-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.2 SR1 (§2014:14.9.4.2 SR1): "Identifier-1 shall
      *> be defined as an alphanumeric, national, or program-pointer
      *> data item." TARGET is numeric, in the format that has the ON
      *> OVERFLOW phrase. The control describes it as alphanumeric.
      *> Fails if a compiler checks identifier-1 only in the format
      *> that has ON EXCEPTION. The accepted categories are those of
      *> g2002-call-on-overflow-operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A      PIC X(4) VALUE "AAAA".
       01 TARGET PIC 9(8) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL TARGET USING A ON OVERFLOW DISPLAY "OVERFLOW" END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL02S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED WITH " L
           EXIT PROGRAM.
       END PROGRAM G2CAL02S.
       END PROGRAM G2CAL02.
