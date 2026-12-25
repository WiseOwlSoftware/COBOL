      *>--- conformance-case
      *> id: strong02-initialize-program-pointer-by-pointer
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4, 2002-GR-8.5.2-T3.8]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The syntax rule of INITIALIZE names the category, and
      *>    the table of classes keeps data-pointer and program-pointer
      *>    apart in the class pointer"}
      *> control: strong02_initialize_replacing_by_valid_senders
      *> source-format: fixed
      *>---
      *> §2002:14.8.19.2 SR3 (§2014:14.9.19.2 SR3, §2023:14.9.20.3
      *> SR4): for the category program-pointer "a SET statement with
      *> identifier-2 as the sending operand and an item of the
      *> specified category as the receiving operand shall be valid".
      *> P2 is a data-pointer, which SET does not store in a
      *> program-pointer.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. S02IPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 P1 USAGE PROGRAM-POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P2 TO ADDRESS OF X
<<         INITIALIZE P1 REPLACING PROGRAM-POINTER DATA BY P2
           DISPLAY "END"
           STOP RUN.
