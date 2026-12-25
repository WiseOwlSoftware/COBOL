      *>--- conformance-case
      *> id: s14_composite_leaves_out_each_kind
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2]
      *> accept: {from: 2014}
      *> requires: [A.3-16, A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 SR2 b), the same at §2014:14.7.6 SR2, for native
      *> arithmetic: when any of the operands is an intrinsic function,
      *> a data item of usage binary-char, binary-short, binary-long,
      *> binary-double, float-short, float-long or float-extended or of
      *> a standard floating-point usage, or a floating-point literal,
      *> "the composite of all other operands shall not contain more
      *> than 31 digits".
      *> F and R have 31 digits after the decimal point, so an operand
      *> with one digit before it makes 32. Each statement has one
      *> operand of a kind the rule leaves out, with the value -1, and
      *> is legal: -1 + 0.75 + 0.5 = 0.25. A compiler that counts one
      *> of these operands refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CLOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC V9(31) VALUE 0.75.
       01 R PIC V9(31).
       01 BC USAGE BINARY-CHAR VALUE -1.
       01 BS USAGE BINARY-SHORT VALUE -1.
       01 BL USAGE BINARY-LONG VALUE -1.
       01 BD USAGE BINARY-DOUBLE VALUE -1.
       01 FS USAGE FLOAT-SHORT VALUE -1.
       01 FL USAGE FLOAT-LONG VALUE -1.
       01 FE USAGE FLOAT-EXTENDED VALUE -1.
       01 FB USAGE FLOAT-BINARY-64 VALUE -1.
       01 E PIC 9.99.
       01 KIND PIC X(16).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "BINARY-CHAR" TO KIND
           MOVE 0.5 TO R
           ADD BC F TO R
           PERFORM SHOW-P
           MOVE "BINARY-SHORT" TO KIND
           MOVE 0.5 TO R
           ADD BS F TO R
           PERFORM SHOW-P
           MOVE "BINARY-LONG" TO KIND
           MOVE 0.5 TO R
           ADD BL F TO R
           PERFORM SHOW-P
           MOVE "BINARY-DOUBLE" TO KIND
           MOVE 0.5 TO R
           ADD BD F TO R
           PERFORM SHOW-P
           MOVE "FLOAT-SHORT" TO KIND
           MOVE 0.5 TO R
           ADD FS F TO R
           PERFORM SHOW-P
           MOVE "FLOAT-LONG" TO KIND
           MOVE 0.5 TO R
           ADD FL F TO R
           PERFORM SHOW-P
           MOVE "FLOAT-EXTENDED" TO KIND
           MOVE 0.5 TO R
           ADD FE F TO R
           PERFORM SHOW-P
           MOVE "FLOAT-BINARY-64" TO KIND
           MOVE 0.5 TO R
           ADD FB F TO R
           PERFORM SHOW-P
           MOVE "FUNCTION" TO KIND
           MOVE 0.5 TO R
           ADD FUNCTION MIN (-1 0) F TO R
           PERFORM SHOW-P
           MOVE "LITERAL" TO KIND
           MOVE 0.5 TO R
           ADD -1.0E0 F TO R
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE R TO E
           DISPLAY KIND E.
