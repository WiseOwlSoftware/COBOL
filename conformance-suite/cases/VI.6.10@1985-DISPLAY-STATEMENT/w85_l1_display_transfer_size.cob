      *>--- conformance-case
      *> id: w85_l1_display_transfer_size
      *> rules: [1985-GR-VI.6.10.4-2, 1985-GR-VI.6.10.4-5]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_display_transfer_size,
      *>   whose rows are the later editions' successors of the
      *>   1985 rows named in `rules`.
      *>   §1985:VI.6.10.4 GR2 "The implementor will define, for
      *>     each hardware device, the size of a data transfer."
      *>   §1985:VI.6.10.4 GR5 "If a hardware device is not
      *>     capable of receiving data of the same size"
      *> The size of a data transfer is the implementor's, so no line of
      *> the output comes near one: the operands of the first DISPLAY
      *> have 1 + 5 + 2 + 5 + 1 = 14 characters in all, those of the
      *> second have 9.
      *>   §1985:VI.6.10.4 GR5 b): data smaller than the transfer is
      *>     stored aligned to the left in the receiving device.
      *>   §1985:VI.6.10.4 GR6: the five operands are transferred in
      *>     their sequence without a new position in between.
      *> A compiler that aligns a short line to the right, or that
      *> transfers each operand for itself, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPXFR85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MID PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" MID "][" MID "]"
           DISPLAY "TAIL=SEEN"
           STOP RUN.
