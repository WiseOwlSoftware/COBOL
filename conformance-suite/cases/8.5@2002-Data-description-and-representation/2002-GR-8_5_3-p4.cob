      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p4
      *> rules: [2002-GR-8.5.3-p4, 2014-GR-8.5.3-p4]
      *> flag: {kind: syntax, at: [2002, 2014], why: "The TYPEDEF
      *>    clause violates syntax rule 1 of the clause"}
      *> control: typedef_of_an_elementary_item_control
      *> source-format: fixed
      *>---
      *> §2002:8.5.3 and §2014:8.5.3: "Elementary items cannot be
      *> strongly typed." §2002:13.16.56.2 SR1 and §2014:13.18.58.2
      *> SR1 say it of the clause: "If the subject of the entry is an
      *> elementary item, the STRONG phrase shall not be specified."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 MY-TYPE TYPEDEF STRONG PIC X(5).
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       M-P.
           DISPLAY W.
           STOP RUN.
