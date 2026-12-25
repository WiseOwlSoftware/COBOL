      *>--- conformance-case
      *> id: 1985-SR-VI_6_23_3-2
      *> rules: [1985-SR-VI.6.23.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_23_3-2-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR2: "Identifier-1 and identifier-2 must each
      *> reference an index data item or an elementary item described
      *> as an integer." FRC, identifier-2 of the marked statement, is
      *> numeric and not an integer. Fails if only its class is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 NUM PIC 99 VALUE 3.
       01 FRC PIC 9V9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
<<         SET IX TO FRC.
           SET NUM TO IX.
           DISPLAY "DONE".
           STOP RUN.
