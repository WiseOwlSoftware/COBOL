      *>--- conformance-case
      *> id: 1985-SR-VI_6_11_3-3-control
      *> rules: [1985-SR-VI.6.11.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.11.3 SR3: "The composite of operands, which is the
      *> hypothetical data item resulting from the superimposition of
      *> all receiving data items (except the REMAINDER data item) of a
      *> given statement aligned on their decimal points, must not
      *> contain more than 18 digits." The program without the
      *> violation; the control of 1985-SR-VI_6_11_3-3. B and D give 18
      *> digits. The divisor A has a decimal place and is no receiving
      *> data item: fails if it is counted, which gives 19.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 2.
       01  B PIC 9(18) VALUE 10.
       01  C PIC V9 VALUE .5.
       01  D PIC 99 VALUE 50.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE A INTO B D.
           DISPLAY "DONE".
           STOP RUN.
