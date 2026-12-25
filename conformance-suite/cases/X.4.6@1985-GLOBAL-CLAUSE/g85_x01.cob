      *>--- conformance-case
      *> id: g85_x01
      *> rules: [1985-SR-X.4.6.3-2]
      *> flag: {kind: syntax, at: [85], conflict: "two entries with
      *>    the GLOBAL clause describe an item of the name G-ITEM"}
      *> control: g85_x01-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.6.3 SR2: "In the same Data Division, the data
      *> description entries for any two data items for which the same
      *> data-name is specified must not include the GLOBAL clause."
      *> Two items of one Data Division have the name G-ITEM, and the
      *> entry of each includes the GLOBAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XGF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G-ITEM GLOBAL PIC X VALUE "A".
<<     01  G-ITEM GLOBAL PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
