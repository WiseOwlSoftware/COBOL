      *>--- conformance-case
      *> id: pb449-set-up-by-non-index-receiver
      *> rules: [SR-14.9.39.3-23, 2014-SR-14.9.35.2-23,
      *>    2002-SR-14.8.35.2-22, SR-14.9.39.3-29,
      *>    2014-SR-14.9.35.2-29]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb449-set-up-by-non-index-receiver-control
      *> source-format: fixed
      *>---
      *> The receiver of the marked SET statement is an integer data
      *> item. Three formats are written with UP BY, and the item is an
      *> operand of none: identifier-9 shall be a data-pointer
      *> (§2023:14.9.39.3 SR23), data-name-2 shall be defined in the
      *> CAPACITY phrase of an OCCURS clause (SR29, from 2014), and the
      *> third takes an index-name. A receiver that breaks one of the
      *> two rules breaks the other or fits its format, so no program
      *> breaks either alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB449N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET WS-N UP BY 4
           DISPLAY "DONE"
           STOP RUN.
