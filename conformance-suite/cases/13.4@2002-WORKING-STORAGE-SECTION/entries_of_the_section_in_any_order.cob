      *>--- conformance-case
      *> id: entries_of_the_section_in_any_order
      *> rules: [2002-FMT-13.4.1, 2002-FMT-13.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.4.1: 77-level entries, constant entries and
      *> record description entries, each as often as the program
      *> needs and in any order.
      *> A record comes first, then a constant, a 77 item, a
      *> constant computed from the first, a record of its length,
      *> a 77 item again.
      *> Fails if an order is refused or an item does not have its
      *> own value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  R1-A PIC X(2) VALUE "R1".
       01  C1 CONSTANT AS 2.
       77  I1 PIC X(C1) VALUE "I1".
       01  C2 CONSTANT AS C1 * 2 + 1.
       01  R2 PIC X(C2) VALUE ALL "R2".
       77  I2 PIC X VALUE "2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY R1 " " I1 " " R2 " " I2
           STOP RUN.
