      *>--- conformance-case
      *> id: GR-8_5_1_6_5-p2-boolean-first
      *> rules: [GR-8.5.1.6.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.5 p2: the alignment of a strongly-typed group
      *> "shall be coincident with the first item when that item is a
      *> national group item or a data item of class boolean,
      *> message-tag, object, or pointer."
      *> Derivation: V begins with its bit item B1, so there is no
      *> filler before it: V is the byte of B1 and the three characters
      *> of X1, 4 bytes in all. W, of the same type, receives them: B1
      *> and X1 keep their class and their values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  B1 PIC 1(8) USAGE BIT.
           05  X1 PIC X(3).
       01  V TYPE T.
       01  W TYPE T.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH (V) TO N-E
           DISPLAY "BYTES" N-E
           MOVE B"10110001" TO B1 OF V
           MOVE "XYZ" TO X1 OF V
           MOVE V TO W
           IF B1 OF W = B"10110001" DISPLAY "BITS KEPT"
           ELSE DISPLAY "BITS LOST" END-IF
           DISPLAY X1 OF W
           STOP RUN.
