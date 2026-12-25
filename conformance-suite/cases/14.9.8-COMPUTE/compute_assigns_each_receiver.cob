      *>--- conformance-case
      *> id: compute_assigns_each_receiver
      *> rules: [GR-14.9.8.1-p1, SR-14.9.8.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:14.9.8.1 p1 (GR-14.9.8.1-p1): "The
      *> COMPUTE statement assigns to one or more data items the value
      *> of an arithmetic or boolean expression."
      *> One arithmetic expression is assigned to two data items: A=085
      *> and B= 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPASGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 40.
       01 A PIC 999.
       01 B PIC ZZ9.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE A B = X * 2 + 5.
           MOVE A TO E.
           DISPLAY "A=[" E "]".
           DISPLAY "B=[" B "]".
           STOP RUN.
