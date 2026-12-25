      *>--- conformance-case
      *> id: code-identifier-national
      *> rules: [2002-SR-13.16.12.2-2, 2014-SR-13.18.12.2-2,
      *>    SR-13.18.12.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code-identifier-national-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.12.2 SR2: "Identifier-1 shall represent an
      *> alphanumeric data item" (§2014:13.18.12.2 SR2, §2023:13.18.12.3
      *> SR2: "shall reference an alphanumeric data item"). NAT is
      *> national. A compiler that refuses only a numeric item accepts
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEINAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "codeinat.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  NAT PIC N(2) VALUE N"AB".
       01  ALN PIC X(2) VALUE "AB".
       REPORT SECTION.
<<     RD  R1 CODE IS NAT.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
