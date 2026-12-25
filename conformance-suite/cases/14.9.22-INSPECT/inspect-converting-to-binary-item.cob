      *>--- conformance-case
      *> id: inspect-converting-to-binary-item
      *> rules: [2002-SR-14.8.21.2-2, 2014-SR-14.9.21.2-2,
      *>    SR-14.9.22.3-2, 1985-SR-VI.6.18.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-delimiter-and-converting-operands-control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR2 (§2002:14.8.21.2 SR2, §2014:14.9.21.2
      *> SR2; §1985:VI.6.18.3 SR2 without national): identifier-3 to identifier-n "shall reference an
      *> elementary item described implicitly or explicitly as usage
      *> display or national." Identifier-7, the last of them, is a
      *> binary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSCNV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "AB1A".
       01 N PIC 9 VALUE 0.
       01 E PIC 9(4) BINARY VALUE 7.
       01 Y PIC X(2) VALUE "YZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING N FOR CHARACTERS BEFORE INITIAL "1".
           IF N = 2 DISPLAY "TWO BEFORE" ELSE DISPLAY "WRONG".
<<         INSPECT X CONVERTING "AB" TO E.
           DISPLAY X.
           STOP RUN.
