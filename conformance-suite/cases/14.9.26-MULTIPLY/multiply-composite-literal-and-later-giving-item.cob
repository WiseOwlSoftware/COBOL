      *>--- conformance-case
      *> id: multiply-composite-literal-and-later-giving-item
      *> rules: [SR-14.9.26.3-4, 2014-SR-14.9.25.2-4,
      *>    2002-SR-14.8.25.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: multiply_composite_literal_and_later_giving_item_control
      *> source-format: fixed
      *>---
      *> §2023:14.9.26.3 SR4: the composite of operands "is determined by
      *> using all of the operands in the statement", and by
      *> §2023:14.7.7 2) a) it "shall not contain more than 31 digits".
      *> The literal gives 12 decimal places and the second GIVING item
      *> 20 integer places: 32 digits. A compiler that leaves out the
      *> literal has 20 digits, and one that takes the first GIVING item
      *> alone has 19 + 12 = 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULCMPLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(10) VALUE 2.
       01 R1 PIC 9(19) VALUE 7.
       01 R2 PIC 9(20) VALUE 7.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MULTIPLY 0.000000000001 BY B GIVING R1 R2
           MOVE R2 TO E
           DISPLAY E
           STOP RUN.
