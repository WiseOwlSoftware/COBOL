      *>--- conformance-case
      *> id: GR-14_6_8_5-p1
      *> rules: [GR-14.6.8.5-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.8.5 (GR-14.6.8.5-p1): "The data in the sending
      *> operand is transferred, after any necessary conversion, to
      *> the receiving character positions and ..."
      *> Left alignment, space filling and truncation: any other
      *> alignment prints other brackets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5).
       01 WS-B PIC X(3).
       01 WS-C PIC A(4).
       PROCEDURE DIVISION.
           MOVE "AB" TO WS-A
           MOVE "ABCDEFG" TO WS-B
           MOVE "XY" TO WS-C
           DISPLAY "[" WS-A "]"
           DISPLAY "[" WS-B "]"
           DISPLAY "[" WS-C "]"
           STOP RUN.
