      *>--- conformance-case
      *> id: initialize-category-that-no-item-has
      *> rules: [1985-SR-VI.6.17.3-2, 2002-SR-14.8.19.2-3,
      *>    2014-SR-14.9.19.2-3, SR-14.9.20.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: initialize-category-that-no-item-has-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR2: "Each category stated in the REPLACING
      *> phrase must be a permissible category as a receiving operand
      *> in a MOVE statement where the corresponding data item
      *> referenced by identifier-2 or literal-1 is used as the sending
      *> operand." §2002:14.8.19.2 SR3, §2014:14.9.19.2 SR3 and
      *> §2023:14.9.20.3 SR4 ask for a valid MOVE to an item of each
      *> category specified too. NUMERIC is stated, and G has no
      *> numeric item. S is alphabetic: it must not be moved to a
      *> numeric item (§1985:VI.6.19.4 GR3a).
      *> Fails if only the MOVE statements to the items of G are
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INICATN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  X PIC X(3) VALUE "XYZ".
       01  S PIC A(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE G REPLACING ALPHANUMERIC BY "P" NUMERIC BY S.
           DISPLAY "(" X ")".
           STOP RUN.
