      *>--- conformance-case
      *> id: pb7028_storage_boundaries_85
      *> rules: [1985-GR-IV.4.3.7-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.4.3.7 p1 (cite.py: OK): "Some
      *> computer memories are organized in such a way that there are
      *> natural addressing boundaries in the computer memory (e.g.,
      *> word boundaries, half-word boundaries, byte boundaries). The
      *> way in which data is stored is determined by the object
      *> program, and need not respect these natural boundaries." A
      *> program that does not ask for synchronization (no
      *> SYNCHRONIZED clause) therefore sees its items stored one
      *> after the other in the order of the record description,
      *> whatever boundaries the machine has. Automatic alignment is
      *> allowed "except, within a record, data items whose usage is
      *> DISPLAY" (§1985:VI.5.13.4 GR9, cite.py: OK), so a group of
      *> items of usage DISPLAY is the character string of its items.
      *> The record REC has items of one, three, one and two
      *> characters (1, 222, 3, 44) in a row, so their sizes fit no
      *> word boundary. The group is shown, moved to a seven-character
      *> item, and its middle part is read through a reference
      *> modifier.
      *> Derivation: A: the group REC is the concatenation of its
      *> items, 1222344 (7 characters, no filler between the items).
      *> B: the group move to the alphanumeric item COPY-7 of seven
      *> characters gives the same string. C: the characters 5 and 6
      *> of the string, the item C and the first character of D, are
      *> 34. D: the REDEFINES item R2 over the second and third items
      *> shows the 4 characters at positions 2 to 5, 2223.
      *> How it can fail: a compiler that aligns an item to a boundary
      *> and so inserts a filler into the group (a longer string, or
      *> the items at other positions).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028BND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC X VALUE "1".
           05  B PIC X(3) VALUE "222".
           05  C PIC X VALUE "3".
           05  D PIC X(2) VALUE "44".
       01  R2 REDEFINES REC.
           05  FILLER PIC X.
           05  MID PIC X(4).
           05  FILLER PIC XX.
       01  COPY-7 PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " REC.
           MOVE REC TO COPY-7.
           DISPLAY "B " COPY-7.
           DISPLAY "C " REC (5:2).
           DISPLAY "D " MID.
           STOP RUN.
