      *>--- conformance-case
      *> id: sign-clause-of-an-item-in-a-binary-group
      *> rules: [2002-SR-13.16.50.2-2, 2014-SR-13.18.52.2-2,
      *>    SR-13.18.52.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sign-clause-of-an-item-in-a-display-group
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.3 SR2: "The usage of an elementary item for which
      *> the SIGN clause is specified shall be display or national."
      *> K has usage binary from its group U, and its own entry has no USAGE
      *> clause. Fails if the USAGE clause of the entry is looked at instead
      *> of the usage of the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNGRPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE BINARY.
<<         05  K PIC S9(3) SIGN IS LEADING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
