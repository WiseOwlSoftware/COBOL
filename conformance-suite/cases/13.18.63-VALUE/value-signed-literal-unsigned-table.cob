      *>--- conformance-case
      *> id: value-signed-literal-unsigned-table
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-table-and-condition-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR3 and §2014:13.18.63.2 SR3: "If a signed
      *> numeric literal is specified, the subject of the entry shall
      *> be a signed numeric data item." §2023:13.18.63.3 SR3 adds the
      *> numeric-edited item with a representation of a sign. The rule
      *> is one of all formats. The literal is +5, which the PICTURE
      *> clause can hold, so only its sign is wrong.
      *> Here format 2: T1 has no sign. A compiler that checks the
      *> data-item format only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
<<         05  T1 PIC 9 OCCURS 2 VALUES +5 FROM (1).
       01  C1 PIC S9 VALUE 5.
           88  C1-5 VALUE +5.
       01  G2.
           05  T2 PIC N(3) OCCURS 2 VALUES N"ABC" FROM (1).
       01  C2 PIC N(3) VALUE N"ABC".
           88  C2-ABC VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF T1 (1) = 5 AND T1 (2) = 5 DISPLAY "TABLE 5".
           IF C1-5 DISPLAY "CONDITION 5".
           IF T2 (1) = N"ABC" AND T2 (2) = N"ABC"
               DISPLAY "TABLE ABC".
           IF C2-ABC DISPLAY "CONDITION ABC".
           STOP RUN.
