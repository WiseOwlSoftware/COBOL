      *>--- conformance-case
      *> id: SR-8_8_2-1
      *> rules: [SR-8.8.2-1, GR-8.7.2-T2.1, SR-8.8.2-p1, GR-8.7.2-p1,
      *>    GR-8.7.2-T1.1, GR-8.7.2-T1.2, GR-8.7.2-T1.3,
      *>    2014-SR-8.8.2-1, 2014-GR-8.7.2-p1, 2014-GR-8.7.2-T1.1,
      *>    2014-GR-8.7.2-T1.2, 2014-GR-8.7.2-T1.3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR1 and §2014:8.8.2 SR1: an expression begins with
      *> "(", an identifier of a boolean item, a boolean literal or
      *> B-NOT. The four expressions begin so. §2023:8.7.2 gives the
      *> operators: B-NOT is negation, B-AND conjunction, B-XOR
      *> exclusive and B-OR inclusive disjunction. With 1100 and 1010
      *> each operator has a result of its own: 0011, 1000, 0110 and
      *> 1110.
      *> Fails if one of the four beginnings is refused or an operator
      *> does the operation of another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BA      PIC 1(4) USAGE DISPLAY VALUE B"1100".
       01  BB      PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01  R1      PIC 1(4) USAGE DISPLAY.
       01  R2      PIC 1(4) USAGE DISPLAY.
       01  R3      PIC 1(4) USAGE DISPLAY.
       01  R4      PIC 1(4) USAGE DISPLAY.
       01  RX      PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = B-NOT BA
           COMPUTE R2 = (BA B-AND BB)
           COMPUTE R3 = B"1100" B-XOR BB
           COMPUTE R4 = BA B-OR BB
           MOVE R1 TO RX
           DISPLAY RX
           MOVE R2 TO RX
           DISPLAY RX
           MOVE R3 TO RX
           DISPLAY RX
           MOVE R4 TO RX
           DISPLAY RX
           STOP RUN.
