      *>--- conformance-case
      *> id: initialize-numeric-by-an-alphabetic-item
      *> rules: [1985-SR-VI.6.17.3-2, 2002-SR-14.8.19.2-3,
      *>    2014-SR-14.9.19.2-3, SR-14.9.20.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: initialize-numeric-by-an-alphabetic-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR2: "Each category stated in the REPLACING
      *> phrase must be a permissible category as a receiving operand in
      *> a MOVE statement where the corresponding data item referenced
      *> by identifier-2 or literal-1 is used as the sending operand."
      *> §2002:14.8.19.2 SR3, §2014:14.9.19.2 SR3 and §2023:14.9.20.3
      *> SR4 ask for a valid MOVE for each category too.
      *> The first phrase complies. In the second, identifier-2 is an
      *> alphabetic data item, and "an alphabetic data item must not be
      *> moved to a numeric or numeric edited data item"
      *> (§1985:VI.6.19.4 GR3a). In the control it is numeric. Fails if
      *> the check runs for the first phrase or for ALPHANUMERIC only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITNAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3) VALUE 7.
           05  X PIC X(3) VALUE "XYZ".
       01  S PIC A(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE G REPLACING ALPHANUMERIC BY "P" NUMERIC BY S.
           DISPLAY G.
           STOP RUN.
