      *>--- conformance-case
      *> id: strong02_corresponding_in_the_order_of_the_first_group
      *> rules: [2002-GR-14.6.5-p3, 2014-GR-14.7.5-p3, GR-14.7.6-p3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.6.5, the same at §2014:14.7.5 and §2023:14.7.6: "The
      *> implied statements are executed in the order in which the
      *> elements in the group data item immediately following
      *> CORRESPONDING are specified."
      *> The implied MOVE of N truncates a digit in locale editing,
      *> which is EC-LOCALE-SIZE (§2002:13.16.38.4 GR14b), a fatal
      *> condition that interrupts that statement. The exception
      *> procedure shows which of the other two items was moved before
      *> it. G1 has the order A N C, so A is moved and C is not. G2 has
      *> the order C N A, so C is moved and A is not. The receiving
      *> group is the same both times.
      *> Fails if the order is that of the receiving group: the first
      *> line shows A=- C=1.
       >>TURN EC-LOCALE-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC X VALUE "1".
          05 N PIC 9(3) VALUE 123.
          05 C PIC X VALUE "1".
       01 G2.
          05 C PIC X VALUE "2".
          05 N PIC 9(3) VALUE 123.
          05 A PIC X VALUE "2".
       01 G3.
          05 C PIC X VALUE "-".
          05 N PIC Z(4)9 LOCALE SIZE IS 2.
          05 A PIC X VALUE "-".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-SIZE.
       D-P.
           DISPLAY "A=" A OF G3 " C=" C OF G3
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE CORRESPONDING G1 TO G3
           MOVE "-" TO A OF G3 C OF G3
           MOVE CORRESPONDING G2 TO G3
           DISPLAY "END"
           STOP RUN.
