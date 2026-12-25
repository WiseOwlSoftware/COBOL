      *>--- conformance-case
      *> id: inspect-second-counter-alphanumeric
      *> rules: [SR-14.9.22.3-5, 2014-SR-14.9.21.2-5,
      *>    2002-SR-14.8.21.2-5, 1985-SR-VI.6.18.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-second-counter-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR5: "Identifier-2 shall reference an
      *> elementary numeric data item." The rule is SR5 of
      *> §2014:14.9.21.2 and §2002:14.8.21.2 too, and SR6 of
      *> §1985:VI.6.18.3. The TALLYING phrase
      *> has two counters. NC is numeric, CT is not.
      *> Fails if only the first identifier-2 of the phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSCNT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 NC PIC 9(3) VALUE 0.
       01 ND PIC 9(3) VALUE 0.
       01 CT PIC X(3) VALUE "000".
       01 NC-E PIC Z9.
       01 ND-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT X TALLYING NC FOR ALL "A" CT FOR ALL "X".
           MOVE NC TO NC-E.
           MOVE ND TO ND-E.
           DISPLAY NC-E " " ND-E.
           STOP RUN.
