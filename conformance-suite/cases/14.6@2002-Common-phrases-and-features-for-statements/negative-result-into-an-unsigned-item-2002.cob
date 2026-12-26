      *>--- conformance-case
      *> id: negative-result-into-an-unsigned-item-2002
      *> rules: [2002-GR-14.6.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 GR3: the size error condition exists if "the
      *> absolute value of the result of an arithmetic statement
      *> exceeds the largest value that may be contained in the
      *> associated resultant data item".
      *> The largest value of U, PIC 9(2) without a sign, is 99. The
      *> absolute value of 3 - 10 = -7 is 7: no size error, and U takes
      *> the absolute value (§2002:14.8.24.3 GR4b.2: "When an unsigned
      *> numeric item is the receiving item, the absolute value of the
      *> sending operand is moved"). The absolute value of
      *> 7 - 107 = -100 is 100: a size error, and U keeps its 07.
      *> COMPUTE with the result -99 is the last value without one.
      *> Fails if a result below the lowest value of the unsigned item,
      *> which is zero, is a size error, or if only a positive result
      *> is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S1NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U   PIC 9(2) VALUE 3.
       01  N   PIC S9(3) VALUE -99.
       01  U-X PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT 10 FROM U
               ON SIZE ERROR DISPLAY "-7: SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "-7: NO SIZE ERROR"
           END-SUBTRACT
           MOVE U TO U-X
           DISPLAY U-X
           SUBTRACT 107 FROM U
               ON SIZE ERROR DISPLAY "-100: SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "-100: NO SIZE ERROR"
           END-SUBTRACT
           MOVE U TO U-X
           DISPLAY U-X
           COMPUTE U = N
               ON SIZE ERROR DISPLAY "-99: SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "-99: NO SIZE ERROR"
           END-COMPUTE
           MOVE U TO U-X
           DISPLAY U-X
           STOP RUN.
