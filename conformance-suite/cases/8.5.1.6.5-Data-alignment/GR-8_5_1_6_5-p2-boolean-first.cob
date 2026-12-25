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
      *> of X1, 4 in all. U receives those bytes; it has the same items
      *> and no type, so U1 shows the bits and U2 the characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  B1 PIC 1(8) USAGE BIT.
           05  X1 PIC X(3).
       01  V TYPE T.
       01  U.
           05  U1 PIC 1(8) USAGE BIT.
           05  U2 PIC X(3).
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH (V) TO N-E
           DISPLAY "BYTES" N-E
           MOVE B"10110001" TO B1 OF V
           MOVE "XYZ" TO X1 OF V
           MOVE V TO U
           IF U1 = B"10110001" DISPLAY "BITS FIRST"
           ELSE DISPLAY "BITS ELSEWHERE" END-IF
           DISPLAY U2
           STOP RUN.
